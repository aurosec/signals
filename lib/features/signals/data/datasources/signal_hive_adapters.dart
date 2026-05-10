import 'package:hive_ce/hive.dart';
import '../../domain/entities/signal_entity.dart';

class SignalEntityAdapter extends TypeAdapter<SignalEntity> {
  @override
  final int typeId = 0;

  @override
  SignalEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SignalEntity(
      id: fields[0] as String,
      pair: fields[1] as String,
      direction: fields[2] as SignalDirection,
      status: fields[3] as SignalStatus,
      market: fields[4] as SignalMarket,
      timeframe: fields[5] as SignalTimeframe,
      entryPrice: fields[6] as double,
      stopLoss: fields[7] as double,
      takeProfits: (fields[8] as List).cast<TakeProfitLevel>(),
      isVip: fields[9] as bool,
      createdAt: fields[10] as DateTime,
      analysis: fields[11] as String?,
      imageUrl: fields[12] as String?,
      currentPrice: fields[13] as double?,
      activatedAt: fields[14] as DateTime?,
      closedAt: fields[15] as DateTime?,
      closedBy: fields[16] as String?,
      riskRewardRatio: fields[17] as double,
      followersCount: fields[18] as int,
      result: fields[19] as double?,
      closedAtPrice: fields[20] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, SignalEntity obj) {
    writer
      ..writeByte(21)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.pair)
      ..writeByte(2)..write(obj.direction)
      ..writeByte(3)..write(obj.status)
      ..writeByte(4)..write(obj.market)
      ..writeByte(5)..write(obj.timeframe)
      ..writeByte(6)..write(obj.entryPrice)
      ..writeByte(7)..write(obj.stopLoss)
      ..writeByte(8)..write(obj.takeProfits)
      ..writeByte(9)..write(obj.isVip)
      ..writeByte(10)..write(obj.createdAt)
      ..writeByte(11)..write(obj.analysis)
      ..writeByte(12)..write(obj.imageUrl)
      ..writeByte(13)..write(obj.currentPrice)
      ..writeByte(14)..write(obj.activatedAt)
      ..writeByte(15)..write(obj.closedAt)
      ..writeByte(16)..write(obj.closedBy)
      ..writeByte(17)..write(obj.riskRewardRatio)
      ..writeByte(18)..write(obj.followersCount)
      ..writeByte(19)..write(obj.result)
      ..writeByte(20)..write(obj.closedAtPrice);
  }
}

class SignalDirectionAdapter extends TypeAdapter<SignalDirection> {
  @override
  final int typeId = 1;

  @override
  SignalDirection read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0: return SignalDirection.buy;
      case 1: return SignalDirection.sell;
      default: return SignalDirection.buy;
    }
  }

  @override
  void write(BinaryWriter writer, SignalDirection obj) {
    switch (obj) {
      case SignalDirection.buy: writer.writeByte(0); break;
      case SignalDirection.sell: writer.writeByte(1); break;
    }
  }
}

class SignalMarketAdapter extends TypeAdapter<SignalMarket> {
  @override
  final int typeId = 2;

  @override
  SignalMarket read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0: return SignalMarket.crypto;
      case 1: return SignalMarket.forex;
      case 2: return SignalMarket.stocks;
      case 3: return SignalMarket.indices;
      case 4: return SignalMarket.commodities;
      default: return SignalMarket.crypto;
    }
  }

  @override
  void write(BinaryWriter writer, SignalMarket obj) {
    switch (obj) {
      case SignalMarket.crypto: writer.writeByte(0); break;
      case SignalMarket.forex: writer.writeByte(1); break;
      case SignalMarket.stocks: writer.writeByte(2); break;
      case SignalMarket.indices: writer.writeByte(3); break;
      case SignalMarket.commodities: writer.writeByte(4); break;
    }
  }
}

class SignalStatusAdapter extends TypeAdapter<SignalStatus> {
  @override
  final int typeId = 3;

  @override
  SignalStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0: return SignalStatus.pending;
      case 1: return SignalStatus.active;
      case 2: return SignalStatus.tp1Hit;
      case 3: return SignalStatus.tp2Hit;
      case 4: return SignalStatus.tp3Hit;
      case 5: return SignalStatus.fullTarget;
      case 6: return SignalStatus.closedProfit;
      case 7: return SignalStatus.closedLoss;
      case 8: return SignalStatus.cancelled;
      case 9: return SignalStatus.expired;
      case 10: return SignalStatus.stopLoss;
      default: return SignalStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, SignalStatus obj) {
    switch (obj) {
      case SignalStatus.pending: writer.writeByte(0); break;
      case SignalStatus.active: writer.writeByte(1); break;
      case SignalStatus.tp1Hit: writer.writeByte(2); break;
      case SignalStatus.tp2Hit: writer.writeByte(3); break;
      case SignalStatus.tp3Hit: writer.writeByte(4); break;
      case SignalStatus.fullTarget: writer.writeByte(5); break;
      case SignalStatus.closedProfit: writer.writeByte(6); break;
      case SignalStatus.closedLoss: writer.writeByte(7); break;
      case SignalStatus.cancelled: writer.writeByte(8); break;
      case SignalStatus.expired: writer.writeByte(9); break;
      case SignalStatus.stopLoss: writer.writeByte(10); break;
    }
  }
}

class TakeProfitLevelAdapter extends TypeAdapter<TakeProfitLevel> {
  @override
  final int typeId = 4;

  @override
  TakeProfitLevel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TakeProfitLevel(
      index: fields[0] as int,
      price: fields[1] as double,
      percentage: fields[2] as double,
      isHit: fields[3] as bool,
      hitAt: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, TakeProfitLevel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)..write(obj.index)
      ..writeByte(1)..write(obj.price)
      ..writeByte(2)..write(obj.percentage)
      ..writeByte(3)..write(obj.isHit)
      ..writeByte(4)..write(obj.hitAt);
  }
}

class SignalTimeframeAdapter extends TypeAdapter<SignalTimeframe> {
  @override
  final int typeId = 5;

  @override
  SignalTimeframe read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0: return SignalTimeframe.m1;
      case 1: return SignalTimeframe.m5;
      case 2: return SignalTimeframe.m15;
      case 3: return SignalTimeframe.m30;
      case 4: return SignalTimeframe.h1;
      case 5: return SignalTimeframe.h4;
      case 6: return SignalTimeframe.h8;
      case 7: return SignalTimeframe.d1;
      case 8: return SignalTimeframe.w1;
      default: return SignalTimeframe.h1;
    }
  }

  @override
  void write(BinaryWriter writer, SignalTimeframe obj) {
    switch (obj) {
      case SignalTimeframe.m1: writer.writeByte(0); break;
      case SignalTimeframe.m5: writer.writeByte(1); break;
      case SignalTimeframe.m15: writer.writeByte(2); break;
      case SignalTimeframe.m30: writer.writeByte(3); break;
      case SignalTimeframe.h1: writer.writeByte(4); break;
      case SignalTimeframe.h4: writer.writeByte(5); break;
      case SignalTimeframe.h8: writer.writeByte(6); break;
      case SignalTimeframe.d1: writer.writeByte(7); break;
      case SignalTimeframe.w1: writer.writeByte(8); break;
    }
  }
}
