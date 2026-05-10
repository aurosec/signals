// lib/features/signals/presentation/widgets/signal_card.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/signal_entity.dart';

/// Formateador de precios reutilizable
final _priceFormatter = NumberFormat('#,##0.#####', 'en_US');
final _pctFormatter = NumberFormat('+0.00;-0.00', 'en_US');

/// La card enterprise de señal.
/// Soporta: blur VIP, progreso de TPs, dirección, estado, ROI animado.
class SignalCard extends StatelessWidget {
  final SignalEntity signal;
  final bool isVip;
  final bool isHistorical;

  const SignalCard({
    super.key,
    required this.signal,
    required this.isVip,
    this.isHistorical = false,
  });

  // ¿Se debe censurar esta señal?
  bool get _shouldBlur => signal.isVip && !isVip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _shouldBlur
          ? context.push('/paywall')
          : context.push('/signals/${signal.id}'),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: isHistorical ? 0.65 : 1.0,
        child: Container(
          decoration: _cardDecoration(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // ── Fondo con gradiente lateral por dirección ──
                _DirectionAccent(direction: signal.direction),

                // ── Contenido principal ────────────────────────
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CardHeader(signal: signal, shouldBlur: _shouldBlur),
                      const SizedBox(height: 14),
                      _PriceRow(signal: signal, shouldBlur: _shouldBlur),
                      const SizedBox(height: 14),
                      _TpProgressSection(signal: signal, shouldBlur: _shouldBlur),
                      if (!isHistorical && signal.isActive) ...[
                        const SizedBox(height: 10),
                        _OverallProgressBar(signal: signal),
                      ],
                    ],
                  ),
                ),

                // ── VIP Blur overlay (encima de todo) ──────────
                if (_shouldBlur) const _VipBlurOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(0xFF131722),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: signal.isClosed
            ? Colors.white.withValues(alpha: 0.06)
            : _borderColorForStatus(signal.status),
        width: 1,
      ),
      boxShadow: signal.isClosed
          ? []
          : [
              BoxShadow(
                color: _glowColorForDirection(signal.direction)
                    .withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
    );
  }

  Color _borderColorForStatus(SignalStatus status) => switch (status) {
        SignalStatus.active => Colors.white.withValues(alpha: 0.12),
        SignalStatus.tp1Hit ||
        SignalStatus.tp2Hit ||
        SignalStatus.tp3Hit =>
          const Color(0xFF00E676).withValues(alpha: 0.25),
        SignalStatus.fullTarget => const Color(0xFF00E676).withValues(alpha: 0.35),
        SignalStatus.stopLoss => const Color(0xFFFF5252).withValues(alpha: 0.25),
        _ => Colors.white.withValues(alpha: 0.06),
      };

  Color _glowColorForDirection(SignalDirection d) =>
      d == SignalDirection.buy ? const Color(0xFF00E676) : const Color(0xFFFF5252);
}

// ─── Acento lateral por dirección ─────────────────────────────────────────────

class _DirectionAccent extends StatelessWidget {
  final SignalDirection direction;
  const _DirectionAccent({required this.direction});

  @override
  Widget build(BuildContext context) {
    final isBuy = direction == SignalDirection.buy;
    final color = isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252);

    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      child: Container(
        width: 3,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomLeft: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header: par, timeframe, estado, dirección ────────────────────────────────

class _CardHeader extends StatelessWidget {
  final SignalEntity signal;
  final bool shouldBlur;

  const _CardHeader({required this.signal, required this.shouldBlur});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Icono de mercado ────────────────────────────
        _MarketIcon(market: signal.market),
        const SizedBox(width: 10),
        // ── Par + timeframe ─────────────────────────────
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    signal.pair,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (signal.isVip) ...[
                    const SizedBox(width: 6),
                    const _VipTag(),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                signal.timeframe.displayName,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        // ── Dirección + Estado ──────────────────────────
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _DirectionBadge(direction: signal.direction),
            const SizedBox(height: 4),
            _StatusBadge(status: signal.status),
          ],
        ),
      ],
    );
  }
}

class _MarketIcon extends StatelessWidget {
  final SignalMarket market;
  const _MarketIcon({required this.market});

  @override
  Widget build(BuildContext context) {
    final (emoji, color) = switch (market) {
      SignalMarket.crypto => ('₿', const Color(0xFFF7931A)),
      SignalMarket.forex => ('€', const Color(0xFF2196F3)),
      SignalMarket.stocks => ('📈', const Color(0xFF00E676)),
      SignalMarket.commodities => ('🛢', const Color(0xFFFFD700)),
      SignalMarket.indices => ('🏛', const Color(0xFF9E9E9E)),
    };

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}

class _DirectionBadge extends StatelessWidget {
  final SignalDirection direction;
  const _DirectionBadge({required this.direction});

  @override
  Widget build(BuildContext context) {
    final isBuy = direction == SignalDirection.buy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252))
            .withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: (isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252))
              .withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isBuy ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 11,
            color: isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252),
          ),
          const SizedBox(width: 3),
          Text(
            isBuy ? 'COMPRA' : 'VENTA',
            style: TextStyle(
              color: isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final SignalStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      SignalStatus.pending => ('PENDIENTE', Colors.orange),
      SignalStatus.active => ('ACTIVA', const Color(0xFF00E676)),
      SignalStatus.tp1Hit => ('TP1 ✓', const Color(0xFF00E676)),
      SignalStatus.tp2Hit => ('TP2 ✓', const Color(0xFF00E676)),
      SignalStatus.tp3Hit => ('TP3 ✓', const Color(0xFF00E676)),
      SignalStatus.fullTarget => ('✓ COMPLETO', const Color(0xFF00E676)),
      SignalStatus.closedProfit => ('GANANCIA ✓', const Color(0xFF00E676)),
      SignalStatus.closedLoss => ('PÉRDIDA ✗', const Color(0xFFFF5252)),
      SignalStatus.stopLoss => ('SL HIT', const Color(0xFFFF5252)),
      SignalStatus.cancelled => ('CANCELADA', Colors.grey),
      SignalStatus.expired => ('EXPIRADA', Colors.grey),
    };

    return Text(
      label,
      style: TextStyle(
        color: color.withValues(alpha: 0.8),
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _VipTag extends StatelessWidget {
  const _VipTag();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'VIP',
        style: TextStyle(
          color: Colors.black,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ─── Fila de precios: entrada, SL ────────────────────────────────────────────

class _PriceRow extends StatelessWidget {
  final SignalEntity signal;
  final bool shouldBlur;

  const _PriceRow({required this.signal, required this.shouldBlur});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _PriceCell(
          label: 'ENTRADA',
          value: _priceFormatter.format(signal.entryPrice),
          valueColor: Colors.white,
          blur: shouldBlur,
        ),
        const SizedBox(width: 16),
        _PriceCell(
          label: 'STOP LOSS',
          value: _priceFormatter.format(signal.stopLoss),
          valueColor: const Color(0xFFFF5252),
          blur: shouldBlur,
        ),
        const Spacer(),
        // RR Ratio
        if (signal.riskRewardRatio > 0)
          _RRRatio(ratio: signal.riskRewardRatio),
      ],
    );
  }
}

class _PriceCell extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool blur;

  const _PriceCell({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.blur,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.35),
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 3),
        blur
            ? _BlurredText(text: value, style: TextStyle(
                color: valueColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ))
            : Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ],
    );
  }
}

class _RRRatio extends StatelessWidget {
  final double ratio;
  const _RRRatio({required this.ratio});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'R:R',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.35),
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '1:${ratio.toStringAsFixed(1)}',
          style: TextStyle(
            color: ratio >= 2
                ? const Color(0xFF00E676)
                : ratio >= 1
                    ? Colors.orange
                    : Colors.white54,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ─── Sección de Take Profits ──────────────────────────────────────────────────

class _TpProgressSection extends StatelessWidget {
  final SignalEntity signal;
  final bool shouldBlur;

  const _TpProgressSection({required this.signal, required this.shouldBlur});

  @override
  Widget build(BuildContext context) {
    if (signal.takeProfits.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TAKE PROFITS',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.35),
            fontSize: 9,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: signal.takeProfits.map((tp) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: tp.index < signal.takeProfits.length ? 6 : 0,
                ),
                child: _TpChip(tp: tp, blur: shouldBlur),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _TpChip extends StatelessWidget {
  final TakeProfitLevel tp;
  final bool blur;

  const _TpChip({required this.tp, required this.blur});

  @override
  Widget build(BuildContext context) {
    const hitColor = Color(0xFF00E676);
    final pendingColor = Colors.white.withValues(alpha: 0.08);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: tp.isHit ? hitColor.withValues(alpha: 0.1) : pendingColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: tp.isHit ? hitColor.withValues(alpha: 0.35) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'TP${tp.index}',
                style: TextStyle(
                  color: tp.isHit ? hitColor : Colors.white38,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              if (tp.isHit) ...[
                const Spacer(),
                const Icon(Icons.check_circle, size: 10, color: hitColor),
              ],
            ],
          ),
          const SizedBox(height: 3),
          blur
              ? _BlurredText(
                  text: _priceFormatter.format(tp.price),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : Text(
                  _priceFormatter.format(tp.price),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
          Text(
            '${_pctFormatter.format(tp.percentage)}%',
            style: TextStyle(
              color: tp.isHit ? hitColor : Colors.white38,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Barra de progreso general ────────────────────────────────────────────────

class _OverallProgressBar extends StatelessWidget {
  final SignalEntity signal;
  const _OverallProgressBar({required this.signal});

  @override
  Widget build(BuildContext context) {
    final progress = signal.progressPercent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PROGRESO',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(
                color: Color(0xFF00E676),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withValues(alpha: 0.07),
            valueColor: AlwaysStoppedAnimation<Color>(
              progress > 0.7
                  ? const Color(0xFF00E676)
                  : progress > 0.3
                      ? Colors.orange
                      : const Color(0xFF6C63FF),
            ),
            minHeight: 5,
          ),
        ),
      ],
    );
  }
}

// ─── VIP Blur Overlay ─────────────────────────────────────────────────────────

class _VipBlurOverlay extends StatelessWidget {
  const _VipBlurOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      // Solo blur la zona de precios/TPs, el header se ve
      top: 70,
      left: 0,
      right: 0,
      bottom: 0,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            color: const Color(0xFF0D1117).withValues(alpha: 0.55),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.workspace_premium,
                            size: 14, color: Colors.black),
                        SizedBox(width: 5),
                        Text(
                          'Desbloquear VIP',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Blur text helper ─────────────────────────────────────────────────────────

class _BlurredText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _BlurredText({required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Text(text, style: style),
    );
  }
}

// ─── Extension helpers ────────────────────────────────────────────────────────

extension on SignalTimeframe {
  String get displayName => switch (this) {
        SignalTimeframe.m1 => '1M',
        SignalTimeframe.m5 => '5M',
        SignalTimeframe.m15 => '15M',
        SignalTimeframe.m30 => '30M',
        SignalTimeframe.h1 => '1H',
        SignalTimeframe.h4 => '4H',
        SignalTimeframe.h8 => '8H',
        SignalTimeframe.d1 => '1D',
        SignalTimeframe.w1 => '1W',
      };
}
