import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../../domain/entities/signal_entity.dart';

abstract interface class SignalLocalDataSource {
  Future<List<SignalEntity>> getCachedSignals();
  Future<void> cacheSignals(List<SignalEntity> signals);
  Future<void> clearCache();
}

class SignalLocalDataSourceImpl implements SignalLocalDataSource {
  SignalLocalDataSourceImpl();

  static const String _boxName = 'signals_cache';

  Future<Box<SignalEntity>> _openBox() async {
    return await Hive.openBox<SignalEntity>(_boxName);
  }

  @override
  Future<List<SignalEntity>> getCachedSignals() async {
    final box = await _openBox();
    return box.values.toList();
  }

  @override
  Future<void> cacheSignals(List<SignalEntity> signals) async {
    final box = await _openBox();
    await box.clear();
    final Map<String, SignalEntity> signalMap = {
      for (var s in signals) s.id: s
    };
    await box.putAll(signalMap);
  }

  @override
  Future<void> clearCache() async {
    final box = await _openBox();
    await box.clear();
  }
}
