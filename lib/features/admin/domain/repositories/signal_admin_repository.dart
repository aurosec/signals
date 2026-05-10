import 'package:fpdart/fpdart.dart';
import '../../../../core/domain/failures.dart';
import '../../domain/entities/admin_entities.dart';

abstract interface class SignalAdminRepository {
  /// Obtiene estadísticas globales para el dashboard
  Future<Either<Failure, Map<String, dynamic>>> getDashboardStats();

  /// Crea una nueva señal enviándola al backend NestJS
  Future<Either<Failure, String>> createSignal(AdminSignalForm form);

  /// Mueve el Stop Loss a Break Even. 
  /// Debe enviar [expectedVersion] para el bloqueo optimista.
  Future<Either<Failure, Unit>> moveSLToBreakEven({
    required String signalId,
    required int expectedVersion,
    bool sendNotification = true,
  });

  /// Ajusta el Stop Loss manualmente.
  Future<Either<Failure, Unit>> updateStopLoss({
    required String signalId,
    required int expectedVersion,
    required double newSl,
    String? reason,
    bool sendNotification = true,
  });

  /// Actualiza el precio de un Take Profit específico.
  Future<Either<Failure, Unit>> updateTakeProfitPrice({
    required String signalId,
    required int expectedVersion,
    required int tpIndex,
    required double newPrice,
    required double newPercentage,
    bool sendNotification = true,
  });

  /// Cierra una señal (manual o por evento).
  Future<Either<Failure, Unit>> closeSignal({
    required String signalId,
    required int expectedVersion,
    required String reason,
    required double closedAtPrice,
    double? result,
  });

  /// Lista de señales
  Future<Either<Failure, dynamic>> listSignals({
    String? status,
    String? market,
    int limit = 30,
    int page = 1,
  });

  /// Historial de eventos
  Future<Either<Failure, List<dynamic>>> getSignalEventHistory(String signalId);

  /// Agregar TP
  Future<Either<Failure, Unit>> addTakeProfit({
    required String signalId,
    required int expectedVersion,
    required double price,
    required double percentage,
    required bool sendNotification,
  });

  /// Cierre parcial
  Future<Either<Failure, Unit>> partialClose({
    required String signalId,
    required int expectedVersion,
    required double percentage,
    required double closePrice,
    required double profitPercent,
    required bool sendNotification,
  });

  /// Actualizar Meta
  Future<Either<Failure, Unit>> updateSignal({
    required String signalId,
    required int expectedVersion,
    String? analysis,
    String? imageUrl,
    bool? isVip,
  });

  /// Activar Señal
  Future<Either<Failure, Unit>> activateSignal({
    required String signalId,
    required int expectedVersion,
  });

  /// Marcar TP hit
  Future<Either<Failure, Unit>> markTpHit({
    required String signalId,
    required int expectedVersion,
    required int tpIndex,
    required double hitPrice,
    required double profitPercent,
  });

  /// Cancelar señal
  Future<Either<Failure, Unit>> cancelSignal({
    required String signalId,
    required int expectedVersion,
  });
}
