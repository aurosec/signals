// lib/features/admin/domain/entities/admin_signal_form.dart
//
// Formulario de creación/edición de señal para el admin.
// Separado de SignalEntity: el form tiene validaciones propias.

import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../signals/domain/entities/signal_entity.dart';

part 'admin_entities.freezed.dart';
part 'admin_entities.g.dart';

@freezed
abstract class TpFormLevel with _$TpFormLevel {
  const factory TpFormLevel({
    required int index,
    @Default(0.0) double price,
    @Default(0.0) double percentage,
  }) = _TpFormLevel;

  factory TpFormLevel.fromJson(Map<String, dynamic> json) =>
      _$TpFormLevelFromJson(json);
}

@freezed
abstract class AdminSignalForm with _$AdminSignalForm {
  const AdminSignalForm._();

  const factory AdminSignalForm({
    @Default('') String pair,
    @Default(SignalDirection.buy) SignalDirection direction,
    @Default(SignalMarket.crypto) SignalMarket market,
    @Default('h4') String timeframe,
    @Default(0.0) double entryPrice,
    @Default(0.0) double stopLoss,
    @Default([]) List<TpFormLevel> takeProfits,
    @Default(false) bool isVip,
    @Default('') String analysis,
    String? imageUrl,
  }) = _AdminSignalForm;

  factory AdminSignalForm.empty() => const AdminSignalForm(
        takeProfits: [
          TpFormLevel(index: 1),
          TpFormLevel(index: 2),
          TpFormLevel(index: 3),
        ],
      );

  factory AdminSignalForm.fromJson(Map<String, dynamic> json) =>
      _$AdminSignalFormFromJson(json);

  // ── Validaciones ───────────────────────────────────────────────────────────

  List<String> get validationErrors {
    final errors = <String>[];

    if (pair.trim().isEmpty) errors.add('El par es requerido (ej: BTC/USDT)');
    if (entryPrice <= 0) errors.add('El precio de entrada debe ser mayor a 0');
    if (stopLoss <= 0) errors.add('El Stop Loss debe ser mayor a 0');

    final hasAnyTp = takeProfits.any((tp) => tp.price > 0);
    if (!hasAnyTp) errors.add('Agrega al menos un Take Profit');

    if (direction == SignalDirection.buy) {
      if (stopLoss >= entryPrice) {
        errors.add('En COMPRA, el SL debe ser menor al precio de entrada');
      }
      for (final tp in takeProfits.where((t) => t.price > 0)) {
        if (tp.price <= entryPrice) {
          errors.add('TP${tp.index}: debe ser mayor al precio de entrada');
        }
      }
    } else {
      if (stopLoss <= entryPrice) {
        errors.add('En VENTA, el SL debe ser mayor al precio de entrada');
      }
      for (final tp in takeProfits.where((t) => t.price > 0)) {
        if (tp.price >= entryPrice) {
          errors.add('TP${tp.index}: debe ser menor al precio de entrada');
        }
      }
    }

    return errors;
  }

  bool get isValid => validationErrors.isEmpty;

  // ── R:R calculado en tiempo real (para preview en el formulario) ───────────
  double get calculatedRR {
    final validTps = takeProfits.where((t) => t.price > 0);
    if (validTps.isEmpty || stopLoss == 0 || entryPrice == 0) return 0;
    final slDiff = (entryPrice - stopLoss).abs();
    if (slDiff == 0) return 0;
    return (validTps.first.price - entryPrice).abs() / slDiff;
  }

  // ── Para enviar al backend ─────────────────────────────────────────────────
  @override
  Map<String, dynamic> toJson() {
    return {
      'pair': pair.trim().toUpperCase(),
      'direction': direction.name,
      'market': market.name,
      'timeframe': timeframe,
      'entryPrice': entryPrice,
      'stopLoss': stopLoss,
      'takeProfits': takeProfits
          .where((tp) => tp.price > 0)
          .map((tp) => {
                'index': tp.index,
                'price': tp.price,
                'percentage': tp.percentage,
              })
          .toList(),
      'isVip': isVip,
      if (analysis.isNotEmpty) 'analysis': analysis,
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// lib/features/admin/domain/entities/dashboard_stats.dart
// ═════════════════════════════════════════════════════════════════════════════

class DashboardStats {
  final SignalStats signals;
  final UserStats users;
  final NotificationStats notifications;
  final List<RecentSignal> recentSignals;

  const DashboardStats({
    required this.signals,
    required this.users,
    required this.notifications,
    required this.recentSignals,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      signals: SignalStats.fromJson(json['signals']),
      users: UserStats.fromJson(json['users']),
      notifications: NotificationStats.fromJson(json['notifications']),
      recentSignals: (json['recentSignals'] as List)
          .map((e) => RecentSignal.fromJson(e))
          .toList(),
    );
  }
}

class SignalStats {
  final int total;
  final int active;
  final int pending;
  final int closedToday;
  final int winRate;
  final double avgRR;

  const SignalStats({
    required this.total,
    required this.active,
    required this.pending,
    required this.closedToday,
    required this.winRate,
    required this.avgRR,
  });

  factory SignalStats.fromJson(Map<String, dynamic> json) => SignalStats(
        total: json['total'] ?? 0,
        active: json['active'] ?? 0,
        pending: json['pending'] ?? 0,
        closedToday: json['closedToday'] ?? 0,
        winRate: json['winRate'] ?? 0,
        avgRR: (json['avgRR'] ?? 0).toDouble(),
      );
}

class UserStats {
  final int total;
  final int vip;
  final int newThisWeek;

  const UserStats({
    required this.total,
    required this.vip,
    required this.newThisWeek,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) => UserStats(
        total: json['total'] ?? 0,
        vip: json['vip'] ?? 0,
        newThisWeek: json['newThisWeek'] ?? 0,
      );
}

class NotificationStats {
  final int sentToday;
  final int queuePending;

  const NotificationStats({
    required this.sentToday,
    required this.queuePending,
  });

  factory NotificationStats.fromJson(Map<String, dynamic> json) =>
      NotificationStats(
        sentToday: json['sentToday'] ?? 0,
        queuePending: json['queuePending'] ?? 0,
      );
}

class RecentSignal {
  final String id;
  final String pair;
  final String direction;
  final String market;
  final String status;
  final bool isVip;
  final double entryPrice;
  final DateTime createdAt;
  final double? result;
  final int version;

  const RecentSignal({
    required this.id,
    required this.pair,
    required this.direction,
    required this.market,
    required this.status,
    required this.isVip,
    required this.entryPrice,
    required this.createdAt,
    this.result,
    this.version = 0,
  });

  factory RecentSignal.fromJson(Map<String, dynamic> json) => RecentSignal(
        id: json['id'],
        pair: json['pair'],
        direction: json['direction'],
        market: json['market'],
        status: json['status'],
        isVip: json['isVip'] ?? false,
        entryPrice: (json['entryPrice'] ?? 0).toDouble(),
        createdAt: DateTime.parse(json['createdAt']),
        result: json['result']?.toDouble(),
        version: json['version'] ?? 0,
      );
}

class AdminSignalsList {
  final List<RecentSignal> data;
  final int total;

  const AdminSignalsList({required this.data, required this.total});

  factory AdminSignalsList.fromJson(Map<String, dynamic> json) =>
      AdminSignalsList(
        data: (json['signals'] as List)
            .map((e) => RecentSignal.fromJson(e))
            .toList(),
        total: json['total'] ?? 0,
      );
}

class AdminSignalEvent {
  final String id;
  final String type;
  final DateTime createdAt;
  final String? description;
  final Map<String, dynamic>? payload;

  const AdminSignalEvent({
    required this.id,
    required this.type,
    required this.createdAt,
    this.description,
    this.payload,
  });

  factory AdminSignalEvent.fromJson(Map<String, dynamic> json) =>
      AdminSignalEvent(
        id: json['id'] ?? '',
        type: json['type'] ?? '',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : DateTime.now(),
        description: json['description'],
        payload: json['data'] ?? json['payload'],
      );
}

class AdminUserSummary {
  final String uid;
  final String email;
  final String? displayName;
  final String subscriptionTier;
  final String role;
  final DateTime? createdAt;
  final DateTime? subscriptionExpiresAt;

  const AdminUserSummary({
    required this.uid,
    required this.email,
    this.displayName,
    required this.subscriptionTier,
    required this.role,
    this.createdAt,
    this.subscriptionExpiresAt,
  });

  factory AdminUserSummary.fromJson(Map<String, dynamic> json) =>
      AdminUserSummary(
        uid: json['uid'] ?? '',
        email: json['email'] ?? '',
        displayName: json['displayName'],
        subscriptionTier: json['subscriptionTier'] ?? 'free',
        role: json['role'] ?? 'user',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : null,
        subscriptionExpiresAt: json['subscriptionExpiresAt'] != null
            ? DateTime.parse(json['subscriptionExpiresAt'])
            : null,
      );

  bool get isVip => subscriptionTier == 'vip';
  bool get isAdmin => role == 'admin';
  String get displayNameOrEmail => displayName ?? email.split('@').first;
}

