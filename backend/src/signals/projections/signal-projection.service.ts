import { Injectable, Logger } from '@nestjs/common';
import { SignalEventType, SignalEvent, SignalProjection, SignalStatus } from '../events/event.types';

@Injectable()
export class SignalProjectionService {
  private readonly logger = new Logger(SignalProjectionService.name);

  initialState(): SignalProjection {
    return {
      id: '',
      status: SignalStatus.DRAFT,
      symbol: '',
      market: 'crypto',
      direction: 'long',
      entryPrice: 0,
      leverage: 1,
      takeProfits: {
        tp1: { price: 0, percent: 0 },
        tp2: { price: 0, percent: 0 },
        tp3: { price: 0, percent: 0 },
      },
      stopLoss: { price: 0, percent: 0 },
      currentPrice: 0,
      activeTP: 'tp1',
      currentSL: 0,
      pnlPercent: 0,
      title: '',
      analysis: '',
      eventCount: 0,
      tier: 'free',
      visibleTo: [],
      version: 0,
    } as SignalProjection;
  }

  applyEvent(current: SignalProjection, event: SignalEvent): SignalProjection {
    const next = { ...current };
    next.version = event.version; // CRITICAL: Ensure version updates with each event

    switch (event.type) {
      case SignalEventType.SIGNAL_CREATED:
        return this.projectCreated(next, event);
      case SignalEventType.SIGNAL_ACTIVATED:
        return this.projectActivated(next, event);
      case SignalEventType.TP_HIT:
        return this.projectTpHit(next, event);
      case SignalEventType.TP_ROLL:
        return this.projectTpRoll(next, event);
      case SignalEventType.SL_MOVED_BE:
        return this.projectSlMovedBe(next, event);
      case SignalEventType.SL_HIT:
        return this.projectSlHit(next, event);
      case SignalEventType.SIGNAL_CANCELLED:
        return this.projectCancelled(next, event);
      case SignalEventType.NOTE_ADDED:
        next.adminNote = event.data.note as string;
        return next;
      default:
        this.logger.warn(`Unhandled event type: ${event.type}`);
        return next;
    }
  }

  private projectCreated(state: SignalProjection, event: SignalEvent): SignalProjection {
    return {
      ...state,
      id: event.signalId,
      symbol: event.data.symbol,
      market: event.data.market,
      direction: event.data.direction,
      entryPrice: event.data.entryPrice,
      leverage: event.data.leverage || 1,
      takeProfits: event.data.takeProfits,
      stopLoss: event.data.stopLoss,
      title: event.data.title,
      analysis: event.data.analysis,
      tier: event.data.tier || 'free',
      visibleTo: event.data.visibleTo || [],
      status: SignalStatus.DRAFT,
      createdAt: event.createdAt,
      updatedAt: event.createdAt,
    };
  }

  private projectActivated(state: SignalProjection, event: SignalEvent): SignalProjection {
    return {
      ...state,
      status: SignalStatus.ACTIVE,
      activeTP: 'tp1',
      currentSL: state.stopLoss.price,
      lastEventType: event.type,
      updatedAt: event.createdAt,
    };
  }

  private projectTpHit(state: SignalProjection, event: SignalEvent): SignalProjection {
    const tpLevel = event.data.tpLevel as 'tp1' | 'tp2' | 'tp3';
    const nextTP = tpLevel === 'tp1' ? 'tp2' : tpLevel === 'tp2' ? 'tp3' : null;

    return {
      ...state,
      status: nextTP ? SignalStatus.TP_HIT_PARTIAL : SignalStatus.CLOSED_PROFIT,
      activeTP: nextTP,
      pnlPercent: this.calculatePnl(state, event.data.triggeredPrice as number),
      lastEventType: event.type,
      updatedAt: event.createdAt,
    };
  }

  private projectTpRoll(state: SignalProjection, event: SignalEvent): SignalProjection {
    return {
      ...state,
      currentSL: event.data.newSL as number,
      status: SignalStatus.ACTIVE,
      lastEventType: event.type,
      updatedAt: event.createdAt,
    };
  }

  private projectSlMovedBe(state: SignalProjection, event: SignalEvent): SignalProjection {
    return {
      ...state,
      currentSL: event.data.newSL as number,
      status: SignalStatus.BREAKEVEN,
      lastEventType: event.type,
      updatedAt: event.createdAt,
    };
  }

  private projectSlHit(state: SignalProjection, event: SignalEvent): SignalProjection {
    return {
      ...state,
      status: SignalStatus.CLOSED_LOSS,
      pnlPercent: event.data.pnl as number,
      lastEventType: event.type,
      updatedAt: event.createdAt,
    };
  }

  private projectCancelled(state: SignalProjection, event: SignalEvent): SignalProjection {
    return {
      ...state,
      status: SignalStatus.CANCELLED,
      lastEventType: event.type,
      updatedAt: event.createdAt,
    };
  }

  private calculatePnl(state: SignalProjection, currentPrice: number): number {
    const { entryPrice, direction, leverage } = state;
    const priceChange = direction === 'long'
      ? (currentPrice - entryPrice) / entryPrice
      : (entryPrice - currentPrice) / entryPrice;
    return Math.round(priceChange * 100 * (leverage || 1) * 100) / 100;
  }
}
