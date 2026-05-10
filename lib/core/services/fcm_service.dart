// lib/core/services/fcm_service.dart
//
// Servicio único de FCM. Se inicializa una vez en main.dart.
// Responsabilidades:
//   - Solicitar permisos (iOS + Android 13+)
//   - Obtener y registrar el token en el backend
//   - Configurar handlers foreground / background / terminated
//   - Configurar canal de Android con sonido custom
//   - Deep link cuando el usuario toca la notificación
//   - Deep link cuando el usuario toca la notificación

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../network/api_client.dart'; // Tu cliente HTTP existente

part 'fcm_service.g.dart';

// ─── Provider ─────────────────────────────────────────────────────────────────

@Riverpod(keepAlive: true)
FcmService fcmService(Ref ref) {
  return FcmService(
    messaging: FirebaseMessaging.instance,
    apiClient: ref.watch(apiClientProvider),
  );
}

// ─── Background handler — DEBE ser top-level (fuera de la clase) ──────────────
// Dart ejecuta esto en un isolate separado cuando la app está cerrada

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // No puedes acceder a providers ni context aquí.
  // Solo procesa el mensaje y opcionalmente muestra una local notification.
  debugPrint('[FCM Background] type=${message.data['type']} id=${message.data['signalId']}');

  // Mostrar notificación local si el mensaje no tiene 'notification' payload
  // (mensajes data-only no se muestran solos en background)
  if (message.notification == null) {
    await _showLocalNotification(message);
  }
}

Future<void> _showLocalNotification(RemoteMessage message) async {
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
  );

  await plugin.show(
    id: message.hashCode,
    title: message.data['title'] ?? 'Señal actualizada',
    body: message.data['body'] ?? '',
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        'signals_channel',
        'Señales de Trading',
        channelDescription: 'Alertas de señales, TP y SL',
        importance: Importance.max,
        priority: Priority.high,
        sound: const RawResourceAndroidNotificationSound('tp_hit'),
      ),
      iOS: const DarwinNotificationDetails(
        sound: 'tp_hit.wav',
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    ),
  );
}

// ─── FcmService ───────────────────────────────────────────────────────────────

class FcmService {
  final FirebaseMessaging _messaging;
  final ApiClient _apiClient;

  // Canal de notificaciones Android
  static const _channelId = 'signals_channel';
  static const _channelName = 'Señales de Trading';

  // Router — se setea desde main.dart tras la creación del router
  static GoRouter? _router;
  static void setRouter(GoRouter router) => _router = router;

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  FcmService({
    required FirebaseMessaging messaging,
    required ApiClient apiClient,
  })  : _messaging = messaging,
        _apiClient = apiClient;

  // ── Inicialización completa — llama desde main.dart ───────────────────────

  Future<void> initialize() async {
    // 1. Registrar background handler (antes de cualquier otra cosa)
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 2. Crear canal de Android con sonido custom
    await _createAndroidChannel();

    // 3. Solicitar permisos
    final granted = await _requestPermissions();
    if (!granted) return;

    // 4. Obtener y registrar token
    await _registerToken();

    // 5. Escuchar renovaciones de token
    _messaging.onTokenRefresh.listen(_onTokenRefresh);

    // 6. Handler para foreground
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // 7. Handler para cuando el usuario toca notificación (app en background)
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpenedApp);

    // 8. Verificar si se abrió la app desde una notificación (app terminada)
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleDeepLink(initialMessage.data);
    }
  }

  // ── Permisos ──────────────────────────────────────────────────────────────

  Future<bool> _requestPermissions() async {
    if (Platform.isIOS) {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false, // true = notificaciones silenciosas sin pedir permiso
        criticalAlert: false,
        announcement: false,
        carPlay: false,
      );

      final granted = settings.authorizationStatus ==
          AuthorizationStatus.authorized;

      if (!granted) {
        // El usuario denegó — puedes mostrar un dialog explicativo
        debugPrint('[FCM] Permission denied on iOS');
      }
      return granted;
    }

    // Android 13+ (API 33+) — se solicita automáticamente con firebase_messaging 14+
    return true;
  }

  // ── Canal Android ─────────────────────────────────────────────────────────

  Future<void> _createAndroidChannel() async {
    if (!Platform.isAndroid) return;

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Alertas de señales de trading, TP y Stop Loss',
      importance: Importance.max,
      playSound: true,
      // El archivo tp_hit.wav debe estar en android/app/src/main/res/raw/
      sound: RawResourceAndroidNotificationSound('tp_hit'),
      enableVibration: true,
      showBadge: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  // ── Registro de token ─────────────────────────────────────────────────────

  Future<void> _registerToken() async {
    try {
      // En iOS, el token APNS debe estar disponible antes de FCM
      if (Platform.isIOS) {
        await _messaging.getAPNSToken();
      }

      final token = await _messaging.getToken();
      if (token == null) {
        debugPrint('[FCM] Token is null, skipping registration');
        return;
      }

      await _sendTokenToBackend(token);
    } catch (e) {
      debugPrint('[FCM] Error registering token: $e');
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      await _apiClient.post(
        '/notifications/token',
        body: {
          'token': token,
          'platform': Platform.isIOS ? 'ios' : 'android',
          'deviceModel': await _getDeviceModel(),
          'appVersion': await _getAppVersion(),
        },
      );
      debugPrint('[FCM] Token registered with backend');
    } catch (e) {
      // Guarda el token localmente para reintentar después
      debugPrint('[FCM] Failed to register token with backend: $e');
    }
  }

  Future<void> _onTokenRefresh(String newToken) async {
    debugPrint('[FCM] Token refreshed');
    await _sendTokenToBackend(newToken);
  }

  // ── Foreground handler ────────────────────────────────────────────────────
  // Cuando la app está abierta, FCM NO muestra notificación por defecto.
  // Mostramos una local notification manualmente.

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    debugPrint('[FCM Foreground] type=${message.data['type']}');

    final notification = message.notification;
    if (notification == null) return;

    final sound = _soundForType(message.data['type']);

    await _localNotifications.show(
      id: message.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound(sound),
          styleInformation: BigTextStyleInformation(
            notification.body ?? '',
            contentTitle: notification.title,
          ),
        ),
        iOS: DarwinNotificationDetails(
          sound: '$sound.wav',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      // Guardamos la ruta en el payload para el deep link al tocar
      payload: message.data['route'],
    );

    // Manejar tap en la local notification foreground
    _localNotifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (details) {
        if (details.payload != null) {
          _router?.go(details.payload!);
        }
      },
    );
  }

  // ── Background tap handler ────────────────────────────────────────────────

  void _onMessageOpenedApp(RemoteMessage message) {
    debugPrint('[FCM] App opened from background notification');
    _handleDeepLink(message.data);
  }

  // ── Deep link ─────────────────────────────────────────────────────────────

  void _handleDeepLink(Map<String, dynamic> data) {
    final route = data['route'] as String?;
    if (route == null || route.isEmpty) return;

    debugPrint('[FCM] Deep link → $route');

    // GoRouter redirect se encarga de verificar auth antes de navegar
    // Si no está logueado, el guard redirige a login y después vuelve aquí
    _router?.go(route);
  }

  // ── Token de logout ───────────────────────────────────────────────────────

  Future<void> onLogout() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await _apiClient.delete(
          '/notifications/token',
          body: {'token': token},
        );
      }
      await _messaging.deleteToken();
    } catch (e) {
      debugPrint('[FCM] Error on logout cleanup: $e');
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _soundForType(String? type) => switch (type) {
        'signal.tp_hit' || 'signal.target_complete' => 'tp_hit',
        'signal.sl_hit' => 'sl_hit',
        'signal.created' => 'new_signal',
        _ => 'default',
      };

  Future<String> _getDeviceModel() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.utsname.machine;
    } else if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return '${androidInfo.manufacturer} ${androidInfo.model}';
    }
    return 'Unknown Device';
  }

  Future<String> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return '${packageInfo.version}+${packageInfo.buildNumber}';
  }
}
