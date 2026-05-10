// lib/features/signals/domain/entities/signal_entity.dart
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'signal_entity.freezed.dart';
part 'signal_entity.g.dart';

/// Dirección del trade
enum SignalDirection { buy, sell }

/// Estado del ciclo de vida de la señal
enum SignalStatus {
  pending,   // Esperando entrada
  active,    // Entrada ejecutada
  tp1Hit,    // Primer TP alcanzado
  tp2Hit,    // Segundo TP alcanzado
  tp3Hit,    // Tercer TP alcanzado
  fullTarget, // Todos los TPs alcanzados
  closedProfit, // Cerrada manual en ganancias
  closedLoss,   // Cerrada manual en pérdidas
  stopLoss,  // SL tocado
  cancelled, // Cancelada por el admin
  expired,   // Expiró sin entrar
}

/// Mercado del activo
enum SignalMarket { crypto, forex, stocks, commodities, indices }

/// Timeframe de la señal
enum SignalTimeframe {
  m1, m5, m15, m30,
  h1, h4, h8,
  d1, w1
}

/// Representa un nivel de Take Profit individual
@freezed
abstract class TakeProfitLevel with _$TakeProfitLevel {
  const factory TakeProfitLevel({
    required int index,           // 1, 2, 3...
    required double price,
    required double percentage,   // % de ganancia
    @Default(false) bool isHit,
    DateTime? hitAt,
  }) = _TakeProfitLevel;

  factory TakeProfitLevel.fromJson(Map<String, dynamic> json) =>
      _$TakeProfitLevelFromJson(json);
}

/// Entidad principal de señal — inmutable, type-safe
@freezed
abstract class SignalEntity with _$SignalEntity {
  const SignalEntity._(); // Para métodos custom

  const factory SignalEntity({
    required String id,
    required String pair,           // "BTC/USDT", "EUR/USD"
    required SignalDirection direction,
    required SignalStatus status,
    required SignalMarket market,
    required SignalTimeframe timeframe,
    required double entryPrice,
    required double stopLoss,
    required List<TakeProfitLevel> takeProfits,
    required bool isVip,            // Si requiere VIP para ver detalles
    required DateTime createdAt,
    String? analysis,               // Análisis técnico del admin
    String? imageUrl,               // Chart screenshot opcional
    double? currentPrice,           // Precio actual (actualizado por stream)
    DateTime? activatedAt,
    DateTime? closedAt,
    String? closedBy,               // "tp1", "tp2", "sl", "admin"

    // Metadata de rendimiento
    @Default(0.0) double riskRewardRatio,
    @Default(0) int followersCount,
    double? result,
    double? closedAtPrice,
    @Default(0) int version,        // Control de versiones para Optimistic Locking
  }) = _SignalEntity;

  factory SignalEntity.fromJson(Map<String, dynamic> json) =>
      _$SignalEntityFromJson(json);

  // ─── Computed Properties ───────────────────────────────────

  /// % de progreso hacia el TP más alto alcanzable
  double get progressPercent {
    if (status == SignalStatus.stopLoss || currentPrice == null) return 0;
    final entry = entryPrice;
    final target = takeProfits.last.price;
    final current = currentPrice!;

    if (direction == SignalDirection.buy) {
      if (current <= entry) return 0;
      return ((current - entry) / (target - entry)).clamp(0.0, 1.0);
    } else {
      if (current >= entry) return 0;
      return ((entry - current) / (entry - target)).clamp(0.0, 1.0);
    }
  }

  /// Cuántos TPs han sido alcanzados
  int get hitsCount => takeProfits.where((tp) => tp.isHit).length;

  /// % de ganancia potencial máxima
  double get maxPotentialGain {
    if (takeProfits.isEmpty) return 0;
    return takeProfits.last.percentage;
  }

  /// % de pérdida máxima (SL)
  double get maxLoss {
    if (direction == SignalDirection.buy) {
      return ((stopLoss - entryPrice) / entryPrice * 100).abs();
    }
    return ((entryPrice - stopLoss) / entryPrice * 100).abs();
  }

  /// La señal está activa y en curso
  bool get isActive =>
      status == SignalStatus.active ||
      status == SignalStatus.tp1Hit ||
      status == SignalStatus.tp2Hit;

  /// La señal terminó (bien o mal)
  bool get isClosed =>
      status == SignalStatus.fullTarget ||
      status == SignalStatus.stopLoss ||
      status == SignalStatus.cancelled ||
      status == SignalStatus.expired;

  /// Ganó o perdió
  bool? get isWinner {
    if (!isClosed) return null;
    return status == SignalStatus.fullTarget ||
        status == SignalStatus.tp1Hit ||
        status == SignalStatus.tp2Hit ||
        status == SignalStatus.tp3Hit;
  }
}
