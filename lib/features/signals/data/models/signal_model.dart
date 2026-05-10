// lib/features/signals/data/models/signal_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/signal_entity.dart';

/// Modelo de datos que mapea Firestore → SignalEntity.
/// Separa la capa de datos del dominio limpiamente.
class SignalModel {
  final String id;
  final String pair;
  final String direction;
  final String status;
  final String market;
  final String timeframe;
  final double entryPrice;
  final double stopLoss;
  final List<Map<String, dynamic>> takeProfits;
  final bool isVip;
  final DateTime createdAt;
  final String? analysis;
  final String? imageUrl;
  final double? currentPrice;
  final DateTime? activatedAt;
  final DateTime? closedAt;
  final String? closedBy;
  final double riskRewardRatio;
  final int followersCount;

  const SignalModel({
    required this.id,
    required this.pair,
    required this.direction,
    required this.status,
    required this.market,
    required this.timeframe,
    required this.entryPrice,
    required this.stopLoss,
    required this.takeProfits,
    required this.isVip,
    required this.createdAt,
    this.analysis,
    this.imageUrl,
    this.currentPrice,
    this.activatedAt,
    this.closedAt,
    this.closedBy,
    this.riskRewardRatio = 0,
    this.followersCount = 0,
  });

  factory SignalModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return SignalModel(
      id: doc.id,
      pair: data['pair'] as String,
      direction: data['direction'] as String,
      status: data['status'] as String,
      market: data['market'] as String,
      timeframe: data['timeframe'] as String,
      entryPrice: (data['entryPrice'] as num).toDouble(),
      stopLoss: (data['stopLoss'] as num).toDouble(),
      takeProfits: List<Map<String, dynamic>>.from(
        data['takeProfits'] as List,
      ),
      isVip: data['isVip'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      analysis: data['analysis'] as String?,
      imageUrl: data['imageUrl'] as String?,
      currentPrice: (data['currentPrice'] as num?)?.toDouble(),
      activatedAt: (data['activatedAt'] as Timestamp?)?.toDate(),
      closedAt: (data['closedAt'] as Timestamp?)?.toDate(),
      closedBy: data['closedBy'] as String?,
      riskRewardRatio: (data['riskRewardRatio'] as num?)?.toDouble() ?? 0,
      followersCount: data['followersCount'] as int? ?? 0,
    );
  }

  // ─── Mapping a Entity ─────────────────────────────────────────────────────

  SignalEntity toEntity() {
    return SignalEntity(
      id: id,
      pair: pair,
      direction: _parseDirection(direction),
      status: _parseStatus(status),
      market: _parseMarket(market),
      timeframe: _parseTimeframe(timeframe),
      entryPrice: entryPrice,
      stopLoss: stopLoss,
      takeProfits: takeProfits
          .map(
            (tp) => TakeProfitLevel(
              index: tp['index'] as int,
              price: (tp['price'] as num).toDouble(),
              percentage: (tp['percentage'] as num).toDouble(),
              isHit: tp['isHit'] as bool? ?? false,
              hitAt: (tp['hitAt'] as Timestamp?)?.toDate(),
            ),
          )
          .toList(),
      isVip: isVip,
      createdAt: createdAt,
      analysis: analysis,
      imageUrl: imageUrl,
      currentPrice: currentPrice,
      activatedAt: activatedAt,
      closedAt: closedAt,
      closedBy: closedBy,
      riskRewardRatio: riskRewardRatio,
      followersCount: followersCount,
    );
  }

  // ─── Parsers seguros ──────────────────────────────────────────────────────

  static SignalDirection _parseDirection(String v) =>
      SignalDirection.values.firstWhere(
        (e) => e.name == v,
        orElse: () => SignalDirection.buy,
      );

  static SignalStatus _parseStatus(String v) =>
      SignalStatus.values.firstWhere(
        (e) => e.name == v,
        orElse: () => SignalStatus.pending,
      );

  static SignalMarket _parseMarket(String v) =>
      SignalMarket.values.firstWhere(
        (e) => e.name == v,
        orElse: () => SignalMarket.crypto,
      );

  static SignalTimeframe _parseTimeframe(String v) =>
      SignalTimeframe.values.firstWhere(
        (e) => e.name == v,
        orElse: () => SignalTimeframe.h1,
      );
}
