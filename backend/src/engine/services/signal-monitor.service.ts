import { Injectable, Logger } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { Firestore } from '@google-cloud/firestore';
import { PriceFeedService } from './price-feed.service';
import { EventStoreService } from '../../signals/events/event-store.service';
import { SignalEventType } from '../../signals/events/event.types';
import { FeatureFlagsService } from '../../config/feature-flags/feature-flags.service';

@Injectable()
export class SignalMonitorService {
  private readonly logger = new Logger(SignalMonitorService.name);

  constructor(
    private readonly firestore: Firestore,
    private readonly priceFeed: PriceFeedService,
    private readonly eventStore: EventStoreService,
    private readonly flags: FeatureFlagsService,
  ) {}

  @Cron('*/30 * * * * *') // Cada 30 segundos
  async monitorSignals() {
    // ── Check Feature Flag ──
    if (!this.flags.isEnabled('ENABLE_PRICE_FEED_AUTOMATION')) {
      return;
    }

    this.logger.log('Iniciando ciclo de monitoreo de señales (30s)...');

    try {
      const activeSignalsSnapshot = await this.firestore
        .collection('signals')
        .where('status', 'in', ['active', 'tp1Hit', 'tp2Hit'])
        .get();

      if (activeSignalsSnapshot.empty) {
        return;
      }

      for (const doc of activeSignalsSnapshot.docs) {
        const signal = { id: doc.id, ...doc.data() };
        await this.evaluateSignal(signal);
      }
      
      this.logger.debug(`Ciclo completado. ${activeSignalsSnapshot.size} señales evaluadas.`);
    } catch (error) {
      this.logger.error('Error durante el ciclo de monitoreo', error.stack);
    }
  }

  private async evaluateSignal(signal: any) {
    const { id, pair, market, direction, takeProfits, stopLoss, isVip, entryPrice } = signal;
    
    const currentPrice = await this.priceFeed.getCurrentPrice(pair, market);
    if (!currentPrice) {
      this.logger.warn(`No price for ${pair} (${market})`);
      return;
    }

    const isBuy = direction === 'buy' || direction === 'long';

    // 1. Evaluar Stop Loss
    const slPrice = typeof stopLoss === 'number' ? stopLoss : stopLoss?.price;
    if (slPrice !== undefined && this.isStopLossHit(isBuy, currentPrice, slPrice)) {
      this.logger.log(`🚨 SL HIT: ${pair} at ${currentPrice}`);
      
      const lossPercent = Math.abs(((currentPrice - entryPrice) / entryPrice) * 100);

      await this.eventStore.append({
        signalId: id,
        type: SignalEventType.SL_HIT,
        data: { 
          pair,
          market,
          isVip: isVip ?? false,
          slPrice: currentPrice,
          triggeredPrice: currentPrice,
          lossPercent,
          hitAt: new Date().toISOString() 
        },
        source: 'automation',
        createdBy: 'system_engine',
      });
      return;
    }

    // 2. Evaluar Take Profits
    if (takeProfits && Array.isArray(takeProfits)) {
      for (let i = 0; i < takeProfits.length; i++) {
        const tp = takeProfits[i];
        const tpPrice = typeof tp === 'number' ? tp : tp?.price;
        
        if (tpPrice !== undefined && tp.isHit !== true && this.isTakeProfitHit(isBuy, currentPrice, tpPrice)) {
          this.logger.log(`🎯 TP${tp.index || i + 1} HIT: ${pair} at ${currentPrice}`);
          
          const isLastTp = i === takeProfits.length - 1;
          const eventType = isLastTp ? SignalEventType.TARGET_COMPLETE : SignalEventType.TP_HIT;
          const profitPercent = Math.abs(((currentPrice - entryPrice) / entryPrice) * 100);
          
          await this.eventStore.append({
            signalId: id,
            type: eventType,
            data: { 
              pair,
              market,
              isVip: isVip ?? false,
              tpIndex: tp.index || i + 1, 
              tpPrice: currentPrice,
              triggeredPrice: currentPrice,
              profitPercent,
              totalProfitPercent: isLastTp ? profitPercent : undefined,
              hitAt: new Date().toISOString(),
            },
            source: 'automation',
            createdBy: 'system_engine',
          });
          
          if (isLastTp) return;
        }
      }
    }
  }

  private isTakeProfitHit(isBuy: boolean, currentPrice: number, tpPrice: number): boolean {
    return isBuy ? currentPrice >= tpPrice : currentPrice <= tpPrice;
  }

  private isStopLossHit(isBuy: boolean, currentPrice: number, slPrice: number): boolean {
    return isBuy ? currentPrice <= slPrice : currentPrice >= slPrice;
  }
}
