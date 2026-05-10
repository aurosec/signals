import { Test, TestingModule } from '@nestjs/testing';
import { SignalProjectionService } from './signal-projection.service';
import { SignalEventType, SignalStatus } from '../events/event.types';

describe('SignalProjectionService', () => {
  let service: SignalProjectionService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [SignalProjectionService],
    }).compile();

    service = module.get<SignalProjectionService>(SignalProjectionService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe('SIGNAL_CREATED', () => {
    it('should create initial projection from SIGNAL_CREATED event', () => {
      const event = {
        type: SignalEventType.SIGNAL_CREATED,
        data: {
          symbol: 'BTCUSDT',
          market: 'crypto',
          direction: 'long',
          entryPrice: 50000,
          takeProfits: {
            tp1: { price: 51000, percent: 50 },
            tp2: { price: 52000, percent: 50 },
          },
          stopLoss: { price: 49000, percent: 100 },
        },
      };

      const projection = service.rebuildProjection([event as any]);

      expect(projection.status).toBe(SignalStatus.PENDING);
      expect(projection.symbol).toBe('BTCUSDT');
      expect(projection.currentStopLoss.price).toBe(49000);
    });
  });

  describe('SIGNAL_ACTIVATED', () => {
    it('should change status to ACTIVE on SIGNAL_ACTIVATED', () => {
      const events = [
        {
          type: SignalEventType.SIGNAL_CREATED,
          data: { symbol: 'BTCUSDT', entryPrice: 50000, stopLoss: { price: 49000 } },
        },
        {
          type: SignalEventType.SIGNAL_ACTIVATED,
          data: { activatedAt: new Date().toISOString() },
        },
      ];

      const projection = service.rebuildProjection(events as any);
      expect(projection.status).toBe(SignalStatus.ACTIVE);
    });
  });

  describe('TP_HIT & SL Movement (Breakeven)', () => {
    it('should move SL to entry price (Breakeven) when TP1 is hit', () => {
      const entryPrice = 50000;
      const events = [
        {
          type: SignalEventType.SIGNAL_CREATED,
          data: { 
            symbol: 'BTCUSDT', 
            entryPrice, 
            stopLoss: { price: 49000 } 
          },
        },
        {
          type: SignalEventType.SIGNAL_ACTIVATED,
          data: { activatedAt: new Date().toISOString() },
        },
        {
          type: SignalEventType.TP_HIT,
          data: { tpLevel: 'tp1', triggeredPrice: 51000, triggeredAt: new Date().toISOString() },
        },
      ];

      const projection = service.rebuildProjection(events as any);
      
      // Verificamos que el TP1 esté marcado como hit
      expect(projection.takeProfits.tp1.isHit).toBe(true);
      // Verificamos la lógica de negocio: SL ahora debe ser el Entry Price (Breakeven)
      expect(projection.currentStopLoss.price).toBe(entryPrice);
    });
  });

  describe('SL_HIT', () => {
    it('should change status to CLOSED and set result to LOSS when SL is hit', () => {
      const events = [
        {
          type: SignalEventType.SIGNAL_CREATED,
          data: { symbol: 'BTCUSDT', entryPrice: 50000, stopLoss: { price: 49000 } },
        },
        {
          type: SignalEventType.SIGNAL_ACTIVATED,
          data: { activatedAt: new Date().toISOString() },
        },
        {
          type: SignalEventType.SL_HIT,
          data: { triggeredPrice: 49000, triggeredAt: new Date().toISOString(), pnl: -2 },
        },
      ];

      const projection = service.rebuildProjection(events as any);
      
      expect(projection.status).toBe(SignalStatus.CLOSED);
      expect(projection.result).toBe('loss');
    });
  });
});
