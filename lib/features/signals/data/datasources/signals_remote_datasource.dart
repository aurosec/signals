// lib/features/signals/data/datasources/signals_remote_datasource.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/signal_entity.dart';
import '../models/signal_model.dart';

part 'signals_remote_datasource.g.dart';

@riverpod
SignalsRemoteDataSource signalsRemoteDataSource(
  Ref ref,
) {
  return SignalsRemoteDataSource(FirebaseFirestore.instance);
}

class SignalsRemoteDataSource {
  final FirebaseFirestore _firestore;

  // Colección en Firestore
  static const _collection = 'signals';

  SignalsRemoteDataSource(this._firestore);

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection(_collection);

  /// Query base — siempre ordenada por createdAt DESC
  Query<Map<String, dynamic>> _baseQuery({
    SignalMarket? market,
    SignalStatus? status,
    int limit = 30,
  }) {
    Query<Map<String, dynamic>> query = _ref;

    if (market != null) {
      query = query.where('market', isEqualTo: market.name);
    }
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    return query.orderBy('createdAt', descending: true).limit(limit);
  }

  Stream<List<SignalModel>> watchSignals({
    SignalMarket? market,
    SignalStatus? status,
    int limit = 30,
  }) {
    return _baseQuery(market: market, status: status, limit: limit)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => SignalModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<SignalModel> watchSignalById(String id) {
    return _ref.doc(id).snapshots().map(
          (doc) => SignalModel.fromFirestore(doc),
        );
  }

  Future<List<SignalModel>> getSignalsHistory({
    required int page,
    int pageSize = 20,
  }) async {
    final snap = await _ref
        .where('status', whereIn: [
          SignalStatus.fullTarget.name,
          SignalStatus.stopLoss.name,
          SignalStatus.cancelled.name,
        ])
        .orderBy('closedAt', descending: true)
        .limit(pageSize)
        .get();

    return snap.docs.map((doc) => SignalModel.fromFirestore(doc)).toList();
  }
}
