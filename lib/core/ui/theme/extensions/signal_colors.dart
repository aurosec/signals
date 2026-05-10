// ═══════════════════════════════════════════════════════════════
// lib/theme/extensions/signal_colors.dart
// ThemeExtension para dominio de trading
// Separa: UI genérica (Material) ↔ Lógica de negocio (Signals)
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../app_colors.dart';

class SignalColors extends ThemeExtension<SignalColors> {
  // Señales de trading (dominio puro)
  final Color buy;
  final Color buyHover;
  final Color buyDim;
  final Color buyBorder;
  
  final Color sell;
  final Color sellHover;
  final Color sellDim;
  final Color sellBorder;
  
  final Color pending;
  final Color pendingHover;
  final Color pendingDim;

  // VIP / Premium
  final Color vipGold;
  final Color vipGoldDim;
  final Color vipGoldBorder;

  // Categorías de mercado
  final Color crypto;
  final Color forex;
  final Color stocks;

  const SignalColors({
    required this.buy,
    required this.buyHover,
    required this.buyDim,
    required this.buyBorder,
    required this.sell,
    required this.sellHover,
    required this.sellDim,
    required this.sellBorder,
    required this.pending,
    required this.pendingHover,
    required this.pendingDim,
    required this.vipGold,
    required this.vipGoldDim,
    required this.vipGoldBorder,
    required this.crypto,
    required this.forex,
    required this.stocks,
  });

  @override
  SignalColors copyWith({
    Color? buy, Color? buyHover, Color? buyDim, Color? buyBorder,
    Color? sell, Color? sellHover, Color? sellDim, Color? sellBorder,
    Color? pending, Color? pendingHover, Color? pendingDim,
    Color? vipGold, Color? vipGoldDim, Color? vipGoldBorder,
    Color? crypto, Color? forex, Color? stocks,
  }) {
    return SignalColors(
      buy: buy ?? this.buy,
      buyHover: buyHover ?? this.buyHover,
      buyDim: buyDim ?? this.buyDim,
      buyBorder: buyBorder ?? this.buyBorder,
      sell: sell ?? this.sell,
      sellHover: sellHover ?? this.sellHover,
      sellDim: sellDim ?? this.sellDim,
      sellBorder: sellBorder ?? this.sellBorder,
      pending: pending ?? this.pending,
      pendingHover: pendingHover ?? this.pendingHover,
      pendingDim: pendingDim ?? this.pendingDim,
      vipGold: vipGold ?? this.vipGold,
      vipGoldDim: vipGoldDim ?? this.vipGoldDim,
      vipGoldBorder: vipGoldBorder ?? this.vipGoldBorder,
      crypto: crypto ?? this.crypto,
      forex: forex ?? this.forex,
      stocks: stocks ?? this.stocks,
    );
  }

  @override
  SignalColors lerp(ThemeExtension<SignalColors>? other, double t) {
    if (other is! SignalColors) return this;
    return SignalColors(
      buy: Color.lerp(buy, other.buy, t)!,
      buyHover: Color.lerp(buyHover, other.buyHover, t)!,
      buyDim: Color.lerp(buyDim, other.buyDim, t)!,
      buyBorder: Color.lerp(buyBorder, other.buyBorder, t)!,
      sell: Color.lerp(sell, other.sell, t)!,
      sellHover: Color.lerp(sellHover, other.sellHover, t)!,
      sellDim: Color.lerp(sellDim, other.sellDim, t)!,
      sellBorder: Color.lerp(sellBorder, other.sellBorder, t)!,
      pending: Color.lerp(pending, other.pending, t)!,
      pendingHover: Color.lerp(pendingHover, other.pendingHover, t)!,
      pendingDim: Color.lerp(pendingDim, other.pendingDim, t)!,
      vipGold: Color.lerp(vipGold, other.vipGold, t)!,
      vipGoldDim: Color.lerp(vipGoldDim, other.vipGoldDim, t)!,
      vipGoldBorder: Color.lerp(vipGoldBorder, other.vipGoldBorder, t)!,
      crypto: Color.lerp(crypto, other.crypto, t)!,
      forex: Color.lerp(forex, other.forex, t)!,
      stocks: Color.lerp(stocks, other.stocks, t)!,
    );
  }

  // ─── Instancias predefinidas ─────────────────────────────────
  static const dark = SignalColors(
    buy: AppDomainColors.buy,
    buyHover: AppDomainColors.buyHover,
    buyDim: AppDomainColors.buyDim,
    buyBorder: AppDomainColors.buyBorder,
    sell: AppDomainColors.sell,
    sellHover: AppDomainColors.sellHover,
    sellDim: AppDomainColors.sellDim,
    sellBorder: AppDomainColors.sellBorder,
    pending: AppDomainColors.pending,
    pendingHover: AppDomainColors.pendingHover,
    pendingDim: AppDomainColors.pendingDim,
    vipGold: AppDomainColors.vipGold,
    vipGoldDim: AppDomainColors.vipGoldDim,
    vipGoldBorder: AppDomainColors.vipGoldBorder,
    crypto: AppDomainColors.crypto,
    forex: AppDomainColors.forex,
    stocks: AppDomainColors.stocks,
  );

  static const light = SignalColors(
    buy: AppDomainColors.buy,
    buyHover: AppDomainColors.buyHover,
    buyDim: Color(0x2610B981), // Más visible en light
    buyBorder: Color(0x6610B981),
    sell: AppDomainColors.sell,
    sellHover: AppDomainColors.sellHover,
    sellDim: Color(0x26F43F5E),
    sellBorder: Color(0x66F43F5E),
    pending: AppDomainColors.pending,
    pendingHover: AppDomainColors.pendingHover,
    pendingDim: Color(0x26F59E0B),
    vipGold: AppDomainColors.vipGold,
    vipGoldDim: Color(0x26F59E0B),
    vipGoldBorder: Color(0x66F59E0B),
    crypto: AppDomainColors.crypto,
    forex: AppDomainColors.forex,
    stocks: AppDomainColors.stocks,
  );
}

// ─── Extension para acceso fácil ──────────────────────────────
extension SignalColorsAccess on BuildContext {
  SignalColors get signalColors => 
    Theme.of(this).extension<SignalColors>() ?? SignalColors.dark;
}
