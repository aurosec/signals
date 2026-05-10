// lib/features/signals/presentation/pages/signal_detail_page.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/signal_entity.dart';
import '../providers/signals_providers.dart';
import '../widgets/signal_card_skeleton.dart';
import '../widgets/signals_states.dart';
import '../../../../features/news/presentation/widgets/context_alert_widget.dart';

final _priceFormatter = NumberFormat('#,##0.#####', 'en_US');
final _dateFormatter = DateFormat('dd MMM yyyy · HH:mm');

/// Página de detalle de señal con toda la información.
/// Recibe [signalId] via GoRouter params.
class SignalDetailPage extends ConsumerWidget {
  final String signalId;

  const SignalDetailPage({super.key, required this.signalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signalAsync = ref.watch(signalDetailStreamProvider(signalId));
    final isVip = ref.watch(isUserVipProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: signalAsync.when(
        data: (result) => result.fold(
          (failure) => Scaffold(
            appBar: AppBar(backgroundColor: Colors.transparent),
            body: SignalsErrorState(
              failure: failure,
              onRetry: () => ref.invalidate(
                signalDetailStreamProvider(signalId),
              ),
            ),
          ),
          (signal) => _SignalDetailContent(signal: signal, isVip: isVip),
        ),
        loading: () => Scaffold(
          appBar: AppBar(backgroundColor: Colors.transparent),
          body: const Padding(
            padding: EdgeInsets.all(16),
            child: SignalCardSkeleton(),
          ),
        ),
        error: (e, _) => Scaffold(
          appBar: AppBar(backgroundColor: Colors.transparent),
          body: SignalsErrorState(
            onRetry: () =>
                ref.invalidate(signalDetailStreamProvider(signalId)),
          ),
        ),
      ),
    );
  }
}

// ─── Contenido principal ──────────────────────────────────────────────────────

class _SignalDetailContent extends StatelessWidget {
  final SignalEntity signal;
  final bool isVip;

  const _SignalDetailContent({
    required this.signal,
    required this.isVip,
  });

  bool get _shouldBlur => signal.isVip && !isVip;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ── App Bar con par como título ──────────────────
        _DetailAppBar(signal: signal),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: SliverList.list(
            children: [
              const SizedBox(height: 16),

              // ── Status card ──────────────────────────────
              _StatusSummaryCard(signal: signal),

              const SizedBox(height: 16),

              // ── Alerta Contextual (Calendario) ───────────
              ContextAlertWidget(signalId: signal.id),

              // ── Precios clave ────────────────────────────
              _PricesCard(signal: signal, blur: _shouldBlur),

              const SizedBox(height: 16),

              // ── TPs detallados ───────────────────────────
              _TakeProfitsCard(signal: signal, blur: _shouldBlur),

              const SizedBox(height: 16),

              // ── Análisis ────────────────────────────────
              if (signal.analysis != null)
                _AnalysisCard(
                  analysis: signal.analysis!,
                  blur: _shouldBlur,
                ),

              if (_shouldBlur) ...[
                const SizedBox(height: 24),
                _UpgradeCallToAction(),
              ],

              // ── Línea de tiempo (Eventos) ────────────────
              const SizedBox(height: 16),
              _EventTimelineCard(signal: signal),

              // ── Metadata ────────────────────────────────
              const SizedBox(height: 16),
              _MetadataCard(signal: signal),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── App Bar ──────────────────────────────────────────────────────────────────

class _DetailAppBar extends StatelessWidget {
  final SignalEntity signal;

  const _DetailAppBar({required this.signal});

  @override
  Widget build(BuildContext context) {
    final isBuy = signal.direction == SignalDirection.buy;
    final directionColor =
        isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252);

    return SliverAppBar(
      backgroundColor: const Color(0xFF0D1117),
      expandedHeight: 110,
      pinned: true,
      stretch: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded,
            color: Colors.white70, size: 20),
        onPressed: () => context.pop(),
      ),
      actions: [
        // Botón de compartir (futuro)
        IconButton(
          icon:
              const Icon(Icons.share_outlined, color: Colors.white38, size: 20),
          onPressed: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(56, 0, 56, 14),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              signal.pair,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: directionColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: directionColor.withValues(alpha: 0.35), width: 1),
              ),
              child: Text(
                isBuy ? 'LONG' : 'SHORT',
                style: TextStyle(
                  color: directionColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Status Summary Card ──────────────────────────────────────────────────────

class _StatusSummaryCard extends StatelessWidget {
  final SignalEntity signal;

  const _StatusSummaryCard({required this.signal});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatCell(
            label: 'ESTADO',
            value: _statusLabel(signal.status),
            valueColor: _statusColor(signal.status),
          ),
          const _VerticalDivider(),
          _StatCell(
            label: 'TPs HITS',
            value: '${signal.hitsCount}/${signal.takeProfits.length}',
            valueColor: const Color(0xFF00E676),
          ),
          const _VerticalDivider(),
          _StatCell(
            label: 'GANANCIA MÁX',
            value:
                '+${signal.maxPotentialGain.toStringAsFixed(2)}%',
            valueColor: const Color(0xFF00E676),
          ),
          const _VerticalDivider(),
          _StatCell(
            label: 'RIESGO MÁX',
            value: '-${signal.maxLoss.toStringAsFixed(2)}%',
            valueColor: const Color(0xFFFF5252),
          ),
        ],
      ),
    );
  }

  String _statusLabel(SignalStatus s) => switch (s) {
        SignalStatus.active => 'ACTIVA',
        SignalStatus.pending => 'PENDIENTE',
        SignalStatus.tp1Hit => 'TP1 ✓',
        SignalStatus.tp2Hit => 'TP2 ✓',
        SignalStatus.tp3Hit => 'TP3 ✓',
        SignalStatus.fullTarget => '✓ COMPLETO',
        SignalStatus.closedProfit => 'CERRADA ✓',
        SignalStatus.closedLoss => 'CERRADA ✗',
        SignalStatus.stopLoss => 'SL HIT',
        SignalStatus.cancelled => 'CANCELADA',
        SignalStatus.expired => 'EXPIRADA',
      };

  Color _statusColor(SignalStatus s) => switch (s) {
        SignalStatus.active ||
        SignalStatus.tp1Hit ||
        SignalStatus.tp2Hit ||
        SignalStatus.tp3Hit ||
        SignalStatus.fullTarget =>
          const Color(0xFF00E676),
        SignalStatus.stopLoss => const Color(0xFFFF5252),
        _ => Colors.orange,
      };
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 36,
        color: Colors.white.withValues(alpha: 0.08),
      );
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatCell({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.35),
            fontSize: 8,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

// ─── Prices Card ──────────────────────────────────────────────────────────────

class _PricesCard extends StatelessWidget {
  final SignalEntity signal;
  final bool blur;

  const _PricesCard({required this.signal, required this.blur});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      title: 'NIVELES DE PRECIO',
      child: Column(
        children: [
          _PriceRow(
            label: 'Precio de entrada',
            value: _priceFormatter.format(signal.entryPrice),
            icon: Icons.login_rounded,
            color: Colors.white,
            blur: false, // La entrada siempre visible
          ),
          const SizedBox(height: 12),
          _PriceRow(
            label: 'Stop Loss',
            value: _priceFormatter.format(signal.stopLoss),
            icon: Icons.block_rounded,
            color: const Color(0xFFFF5252),
            blur: blur,
          ),
          if (signal.currentPrice != null) ...[
            const SizedBox(height: 12),
            _PriceRow(
              label: 'Precio Actual',
              value: _priceFormatter.format(signal.currentPrice!),
              icon: Icons.trending_up_rounded,
              color: const Color(0xFF6C63FF),
              blur: false,
            ),
          ],
          if (signal.riskRewardRatio > 0) ...[
            const SizedBox(height: 14),
            Divider(color: Colors.white.withValues(alpha: 0.07)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Risk/Reward Ratio',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
                Text(
                  '1:${signal.riskRewardRatio.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: signal.riskRewardRatio >= 2
                        ? const Color(0xFF00E676)
                        : Colors.orange,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool blur;

  const _PriceRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.blur,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
            ),
          ),
        ),
        blur
            ? ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ],
    );
  }
}

// ─── Take Profits Card ────────────────────────────────────────────────────────

class _TakeProfitsCard extends StatelessWidget {
  final SignalEntity signal;
  final bool blur;

  const _TakeProfitsCard({required this.signal, required this.blur});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      title: 'TAKE PROFITS',
      child: Column(
        children: signal.takeProfits.asMap().entries.map((entry) {
          final i = entry.key;
          final tp = entry.value;
          final isLast = i == signal.takeProfits.length - 1;

          return Column(
            children: [
              _TpDetailRow(tp: tp, blur: blur),
              if (!isLast) ...[
                const SizedBox(height: 8),
                Divider(color: Colors.white.withValues(alpha: 0.05)),
                const SizedBox(height: 8),
              ],
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _TpDetailRow extends StatelessWidget {
  final TakeProfitLevel tp;
  final bool blur;

  const _TpDetailRow({required this.tp, required this.blur});

  @override
  Widget build(BuildContext context) {
    const hitColor = Color(0xFF00E676);

    return Row(
      children: [
        // Número de TP
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: tp.isHit
                ? hitColor.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: tp.isHit
                  ? hitColor.withValues(alpha: 0.35)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Center(
            child: tp.isHit
                ? const Icon(Icons.check_rounded, color: hitColor, size: 16)
                : Text(
                    '${tp.index}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        // Precio
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              blur
                  ? ImageFiltered(
                      imageFilter:
                          ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: Text(
                        _priceFormatter.format(tp.price),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : Text(
                      _priceFormatter.format(tp.price),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
              if (tp.hitAt != null)
                Text(
                  'Hit: ${_dateFormatter.format(tp.hitAt!)}',
                  style: TextStyle(
                    color: hitColor.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
        // Ganancia %
        Text(
          '+${tp.percentage.toStringAsFixed(2)}%',
          style: TextStyle(
            color: tp.isHit ? hitColor : Colors.white38,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ─── Analysis Card ────────────────────────────────────────────────────────────

class _AnalysisCard extends StatelessWidget {
  final String analysis;
  final bool blur;

  const _AnalysisCard({required this.analysis, required this.blur});

  @override
  Widget build(BuildContext context) {
    Widget content = Text(
      analysis,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.75),
        fontSize: 14,
        height: 1.65,
      ),
    );

    if (blur) {
      content = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: content,
      );
    }

    return _DetailCard(
      title: 'ANÁLISIS TÉCNICO',
      child: content,
    );
  }
}

// ─── Upgrade CTA ──────────────────────────────────────────────────────────────

class _UpgradeCallToAction extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/paywall'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFFD700).withValues(alpha: 0.12),
              const Color(0xFFFFA000).withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFFFD700).withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            const Text('👑', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Desbloquea todo con VIP',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Accede a precios exactos, análisis y señales premium.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFFFFD700),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Metadata Card ────────────────────────────────────────────────────────────

class _MetadataCard extends StatelessWidget {
  final SignalEntity signal;

  const _MetadataCard({required this.signal});

  @override
  Widget build(BuildContext context) {
    return _DetailCard(
      title: 'INFORMACIÓN',
      child: Column(
        children: [
          _MetaRow(label: 'Mercado', value: signal.market.displayName),
          const SizedBox(height: 8),
          _MetaRow(label: 'Timeframe', value: signal.timeframe.name.toUpperCase()),
          const SizedBox(height: 8),
          _MetaRow(
            label: 'Publicada',
            value: _dateFormatter.format(signal.createdAt),
          ),
          if (signal.activatedAt != null) ...[
            const SizedBox(height: 8),
            _MetaRow(
              label: 'Activada',
              value: _dateFormatter.format(signal.activatedAt!),
            ),
          ],
          if (signal.closedAt != null) ...[
            const SizedBox(height: 8),
            _MetaRow(
              label: 'Cerrada',
              value: _dateFormatter.format(signal.closedAt!),
            ),
          ],
          const SizedBox(height: 8),
          _MetaRow(
            label: 'Seguidores',
            value: '${signal.followersCount}',
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetaRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─── Event Timeline Card ──────────────────────────────────────────────────────

class _EventTimelineCard extends StatelessWidget {
  final SignalEntity signal;

  const _EventTimelineCard({required this.signal});

  @override
  Widget build(BuildContext context) {
    // Construir la lista cronológica de eventos
    final events = _buildEvents();

    return _DetailCard(
      title: 'HISTORIAL DE EVENTOS',
      child: Column(
        children: events.asMap().entries.map((entry) {
          final i = entry.key;
          final event = entry.value;
          final isLast = i == events.length - 1;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Línea e icono
                Column(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: event.color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: event.color.withValues(alpha: 0.35),
                          width: 1,
                        ),
                      ),
                      child: Icon(event.icon, size: 12, color: event.color),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 1,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                // Contenido
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _dateFormatter.format(event.timestamp),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  List<_TimelineEvent> _buildEvents() {
    final list = <_TimelineEvent>[];

    // Creada
    list.add(_TimelineEvent(
      title: 'Señal Publicada',
      timestamp: signal.createdAt,
      icon: Icons.notifications_active_rounded,
      color: Colors.blueAccent,
    ));

    // Activada
    if (signal.activatedAt != null) {
      list.add(_TimelineEvent(
        title: 'Señal Activada (Entrada Alcanzada)',
        timestamp: signal.activatedAt!,
        icon: Icons.play_arrow_rounded,
        color: Colors.orangeAccent,
      ));
    }

    // TPs
    for (final tp in signal.takeProfits) {
      if (tp.isHit && tp.hitAt != null) {
        list.add(_TimelineEvent(
          title: 'TP${tp.index} Alcanzado (+${tp.percentage}%)',
          timestamp: tp.hitAt!,
          icon: Icons.check_circle_outline_rounded,
          color: const Color(0xFF00E676),
        ));
      }
    }

    // Cerrada
    if (signal.closedAt != null) {
      final isWin = signal.isWinner ?? false;
      list.add(_TimelineEvent(
        title: isWin ? 'Cerrada con Ganancias' : 'Cerrada (Stop Loss / Manual)',
        timestamp: signal.closedAt!,
        icon: isWin ? Icons.emoji_events_rounded : Icons.cancel_outlined,
        color: isWin ? const Color(0xFF00E676) : const Color(0xFFFF5252),
      ));
    }

    // Ordenar por fecha, más reciente primero
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return list;
  }
}

class _TimelineEvent {
  final String title;
  final DateTime timestamp;
  final IconData icon;
  final Color color;

  _TimelineEvent({
    required this.title,
    required this.timestamp,
    required this.icon,
    required this.color,
  });
}

// ─── Base Card reutilizable ───────────────────────────────────────────────────

class _DetailCard extends StatelessWidget {
  final String? title;
  final Widget child;

  const _DetailCard({this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.07),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

// ─── Extensions ───────────────────────────────────────────────────────────────

extension on SignalMarket {
  String get displayName => switch (this) {
        SignalMarket.crypto => 'Crypto',
        SignalMarket.forex => 'Forex',
        SignalMarket.stocks => 'Acciones',
        SignalMarket.commodities => 'Materias Primas',
        SignalMarket.indices => 'Índices',
      };
}
