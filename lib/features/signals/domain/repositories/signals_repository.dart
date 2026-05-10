// lib/features/signals/domain/repositories/signals_repository.dart

import 'package:fpdart/fpdart.dart';
import '../entities/signal_entity.dart';

/// Errores tipados para el dominio de señales
sealed class SignalsFailure {
  const SignalsFailure();
}

class SignalsNetworkFailure extends SignalsFailure {
  final String message;
  const SignalsNetworkFailure(this.message);
}

class SignalsPermissionFailure extends SignalsFailure {
  const SignalsPermissionFailure();
}

class SignalsNotFoundFailure extends SignalsFailure {
  final String signalId;
  const SignalsNotFoundFailure(this.signalId);
}

class SignalsUnknownFailure extends SignalsFailure {
  final Object error;
  const SignalsUnknownFailure(this.error);
}

/// Contrato del repositorio — solo el dominio, sin Firebase
abstract interface class SignalsRepository {
  /// Stream en tiempo real de todas las señales.
  /// Filtra automáticamente por mercado y rol del usuario.
  Stream<Either<SignalsFailure, List<SignalEntity>>> watchSignals({
    SignalMarket? market,
    SignalStatus? status,
    int limit = 30,
  });

  /// Stream de una señal específica con precio en tiempo real.
  Stream<Either<SignalsFailure, SignalEntity>> watchSignalById(String id);

  /// Obtiene señales históricas (paginadas, para historial).
  Future<Either<SignalsFailure, List<SignalEntity>>> getSignalsHistory({
    required int page,
    int pageSize = 20,
  });

  /// Sigue/deja de seguir una señal (para estadísticas del admin).
  Future<Either<SignalsFailure, Unit>> toggleFollowSignal(String signalId);
}
