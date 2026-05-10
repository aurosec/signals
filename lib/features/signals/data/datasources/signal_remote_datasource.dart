import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/signal_entity.dart';

abstract interface class SignalRemoteDataSource {
  Stream<List<SignalEntity>> watchActiveSignals();
  Future<List<SignalEntity>> getActiveSignals();
  Future<List<SignalEntity>> getHistorySignals();
}

class SignalRemoteDataSourceImpl implements SignalRemoteDataSource {
  SignalRemoteDataSourceImpl(this._firestore);
  final FirebaseFirestore _firestore;

  static const String _collection = 'signals';

  @override
  Stream<List<SignalEntity>> watchActiveSignals() {
    return _firestore
        .collection(_collection)
        .where('status', isNotEqualTo: 'closedProfit') // Simplificado, idealmente varios filtros
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SignalEntity.fromJson({...doc.data(), 'id': doc.id}))
            .where((s) => !s.isClosed)
            .toList());
  }

  @override
  Future<List<SignalEntity>> getActiveSignals() async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('status', isNotEqualTo: 'closedProfit')
        .get();
    
    return snapshot.docs
        .map((doc) => SignalEntity.fromJson({...doc.data(), 'id': doc.id}))
        .where((s) => !s.isClosed)
        .toList();
  }

  @override
  Future<List<SignalEntity>> getHistorySignals() async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('status', whereIn: ['closedProfit', 'closedLoss'])
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();

    return snapshot.docs
        .map((doc) => SignalEntity.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }
}
