import { Injectable, Logger } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { firstValueFrom } from 'rxjs';

export enum MarketType {
  CRYPTO = 'crypto',
  FOREX = 'forex',
  STOCKS = 'stocks',
  COMMODITIES = 'commodities',
  INDICES = 'indices',
}

@Injectable()
export class PriceFeedService {
  private readonly logger = new Logger(PriceFeedService.name);
  private readonly alphaVantageKey = process.env.ALPHAVANTAGE_API_KEY || 'demo';

  constructor(private readonly httpService: HttpService) {}

  /**
   * Obtiene el precio actual de un activo dependiendo de su mercado.
   */
  async getCurrentPrice(symbol: string, market: MarketType | string): Promise<number | null> {
    try {
      if (market === MarketType.CRYPTO) {
        return await this.getBinancePrice(symbol);
      } else if (market === MarketType.FOREX || market === MarketType.STOCKS) {
        return await this.getAlphaVantagePrice(symbol, market);
      } else {
        this.logger.warn(`Mercado no soportado para feeds en vivo: ${market}`);
        return null;
      }
    } catch (error) {
      this.logger.error(`Error obteniendo precio para ${symbol} en ${market}: ${error.message}`);
      return null;
    }
  }

  private async getBinancePrice(symbol: string): Promise<number | null> {
    // Asegurar formato correcto, ej: BTC/USDT -> BTCUSDT
    const cleanSymbol = symbol.replace(/[\/\-]/g, '').toUpperCase();
    const url = `https://api.binance.com/api/v3/ticker/price?symbol=${cleanSymbol}`;
    
    const response = await firstValueFrom(this.httpService.get(url));
    if (response.data && response.data.price) {
      return parseFloat(response.data.price);
    }
    return null;
  }

  private async getAlphaVantagePrice(symbol: string, market: MarketType | string): Promise<number | null> {
    const cleanSymbol = symbol.toUpperCase();
    let url = '';

    if (market === MarketType.FOREX) {
      // Asume formato "EURUSD" o "EUR/USD"
      const cleaned = cleanSymbol.replace(/[\/\-]/g, '');
      if (cleaned.length === 6) {
        const from = cleaned.substring(0, 3);
        const to = cleaned.substring(3, 6);
        url = `https://www.alphavantage.co/query?function=CURRENCY_EXCHANGE_RATE&from_currency=${from}&to_currency=${to}&apikey=${this.alphaVantageKey}`;
        
        const response = await firstValueFrom(this.httpService.get(url));
        const rate = response.data?.['Realtime Currency Exchange Rate']?.['5. Exchange Rate'];
        if (rate) {
          return parseFloat(rate);
        }
      }
    } else if (market === MarketType.STOCKS) {
      url = `https://www.alphavantage.co/query?function=GLOBAL_QUOTE&symbol=${cleanSymbol}&apikey=${this.alphaVantageKey}`;
      
      const response = await firstValueFrom(this.httpService.get(url));
      const price = response.data?.['Global Quote']?.['05. price'];
      if (price) {
        return parseFloat(price);
      }
    }

    return null;
  }
}
