// lib/features/notifications/presentation/providers/notification_preferences_provider.dart

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_ce/hive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/api_client.dart';

part 'notification_preferences_provider.freezed.dart';
part 'notification_preferences_provider.g.dart';

// ─── Estado de preferencias ───────────────────────────────────────────────────

@freezed
abstract class NotificationPreferences with _$NotificationPreferences {
  const factory NotificationPreferences({
    @Default(true) bool crypto,
    @Default(true) bool forex,
    @Default(false) bool stocks,
    @Default(false) bool commodities,
    @Default(true) bool tpAlerts,
    @Default(true) bool newSignals,
    @Default(false) bool economicEvents,
    @Default(false) bool highImpactOnly,
  }) = _NotificationPreferences;

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferencesFromJson(json);
}

// ─── Notifier ─────────────────────────────────────────────────────────────────

@riverpod
class NotificationPreferencesNotifier
    extends _$NotificationPreferencesNotifier {
  static const _hiveBox = 'notification_prefs';
  static const _hiveKey = 'prefs';

  @override
  NotificationPreferences build() {
    // Cargar desde Hive CE (caché local) al iniciar
    final box = Hive.box(_hiveBox);
    final raw = box.get(_hiveKey);

    if (raw is Map) {
      return NotificationPreferences.fromJson(Map<String, dynamic>.from(raw));
    }
    return const NotificationPreferences(); // defaults
  }

  // ── Actualizar un mercado ─────────────────────────────────────────────────

  Future<void> toggleMarket(String market, bool enabled) async {
    final updated = switch (market) {
      'crypto' => state.copyWith(crypto: enabled),
      'forex' => state.copyWith(forex: enabled),
      'stocks' => state.copyWith(stocks: enabled),
      'commodities' => state.copyWith(commodities: enabled),
      _ => state,
    };

    state = updated;
    await _persist(updated);
    await _syncWithBackend(updated);
  }

  // ── Actualizar alertas TP/SL ──────────────────────────────────────────────

  Future<void> toggleTpAlerts(bool enabled) async {
    final updated = state.copyWith(tpAlerts: enabled);
    state = updated;
    await _persist(updated);
    await _syncWithBackend(updated);
  }

  // ── Actualizar calendario económico ───────────────────────────────────────

  Future<void> toggleEconomicEvents(bool enabled) async {
    final updated = state.copyWith(economicEvents: enabled);
    state = updated;
    await _persist(updated);
    await _syncWithBackend(updated);
  }

  Future<void> toggleHighImpactOnly(bool enabled) async {
    final updated = state.copyWith(highImpactOnly: enabled);
    state = updated;
    await _persist(updated);
    await _syncWithBackend(updated);
  }

  // ── Persistencia local ────────────────────────────────────────────────────

  Future<void> _persist(NotificationPreferences prefs) async {
    final box = Hive.box(_hiveBox);
    await box.put(_hiveKey, prefs.toJson());
  }

  // ── Sync con backend ──────────────────────────────────────────────────────

  Future<void> _syncWithBackend(NotificationPreferences prefs) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;

      final apiClient = ref.read(apiClientProvider);
      await apiClient.put(
        '/notifications/preferences',
        body: {
          'token': token,
          'preferences': {
            'markets': {
              'crypto': prefs.crypto,
              'forex': prefs.forex,
              'stocks': prefs.stocks,
              'commodities': prefs.commodities,
            },
            'tpAlerts': prefs.tpAlerts,
            'economicEvents': prefs.economicEvents,
            'highImpactOnly': prefs.highImpactOnly,
          },
        },
      );
    } catch (e) {
      // Si falla el sync, las preferencias locales ya se guardaron en Hive
      // Se reintentará la próxima vez que el usuario haga un cambio
      // Removed print for production compliance
    }
  }
}

