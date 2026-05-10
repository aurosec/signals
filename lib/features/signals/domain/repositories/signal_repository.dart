import 'package:fpdart/fpdart.dart';
import '../../../../core/domain/failures.dart';
import '../entities/signal_entity.dart';

abstract interface class SignalRepository {
  /// Obtiene el flujo de señales activas.
  /// Implementa estrategia de cache-first.
  Stream<Either<Failure, List<SignalEntity>>> getActiveSignals();

  /// Obtiene el historial de señales cerradas.
  Future<Either<Failure, List<SignalEntity>>> getHistorySignals();

  /// Fuerza un refresco de datos desde la red.
  Future<Either<Failure, List<SignalEntity>>> refreshSignals();
}
