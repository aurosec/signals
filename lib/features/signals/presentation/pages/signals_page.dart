// lib/features/signals/presentation/pages/signals_page.dart
//
// Feed principal de señales.
// Integra: ShimmerLoading, stream Firestore, filtros por mercado,
//          stats header, SignalCard con estado VIP/FREE.
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/ui/theme/app_colors.dart';
import '../../domain/entities/signal_entity.dart';
import '../providers/signals_providers.dart';
import '../widgets/signal_card.dart';

// ─────────────────────────────────────────────────────────────
// Página principal
// ─────────────────────────────────────────────────────────────

class SignalsPage extends ConsumerStatefulWidget {
  const SignalsPage({super.key});

  @override
  ConsumerState<SignalsPage> createState() => _SignalsPageState();
}

class _SignalsPageState extends ConsumerState<SignalsPage> {
  SignalMarket? _selectedMarket; // null = Todos

  @override
  Widget build(BuildContext context) {
    final semantic = Theme.of(context).extension<AppSemanticColors>()!;
    final signalsAsync = ref.watch(signalsStreamProvider);

    return Scaffold(
      backgroundColor: semantic.background,
      body: SafeArea(
        child: Column(
          children: [
            // AppBar personalizada
            _SignalsFeedHeader(semantic: semantic),

            // Filtros de mercado
            _MarketFilterRow(
              selected: _selectedMarket,
              onSelect: (m) => setState(() => _selectedMarket = m),
              semantic: semantic,
            ),

            Expanded(
              child: signalsAsync.when(
                data: (result) => result.fold(
                  (failure) => _ErrorState(
                    message: failure.toString(),
                    semantic: semantic,
                    onRetry: () => ref.invalidate(signalsStreamProvider),
                  ),
                  (signals) {
                    // Filtrar por mercado seleccionado
                    final filtered = _selectedMarket == null
                        ? signals
                        : signals
                            .where((s) => s.market == _selectedMarket)
                            .toList();

                    if (filtered.isEmpty) {
                      return _EmptyState(semantic: semantic);
                    }

                    // Stats del periodo
                    final closedSignals = filtered.where((s) => s.isClosed).toList();
                    final winRate = closedSignals.isEmpty
                        ? null
                        : closedSignals
                                .where((s) =>
                                    s.status == SignalStatus.closedProfit)
                                .length /
                            closedSignals.length *
                            100;

                    final totalPips = closedSignals.fold<double>(
                      0,
                      (acc, s) => acc + (s.result ?? 0),
                    );

                    return RefreshIndicator(
                      onRefresh: () async =>
                          ref.invalidate(signalsStreamProvider),
                      color: AppDomainColors.buy,
                      backgroundColor: semantic.card,
                      child: CustomScrollView(
                        slivers: [
                          if (closedSignals.isNotEmpty)
                            SliverToBoxAdapter(
                              child: _StatsHeader(
                                totalPips: totalPips,
                                winRate: winRate,
                                semantic: semantic,
                              ),
                            ),

                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
                            sliver: SliverList.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, i) {
                                final signal = filtered[i];
                                return SignalCard(
                                  signal: signal,
                                  isVip: signal.isVip,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                loading: () => const _ShimmerLoading(),
                error: (e, _) => _ErrorState(
                  message: e.toString(),
                  semantic: semantic,
                  onRetry: () => ref.invalidate(signalsStreamProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

// ─────────────────────────────────────────────────────────────
// Header del feed
// ─────────────────────────────────────────────────────────────

class _SignalsFeedHeader extends StatelessWidget {
  final AppSemanticColors semantic;
  const _SignalsFeedHeader({required this.semantic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: semantic.surface,
        border: Border(
          bottom: BorderSide(color: semantic.borderSubtle, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: const BoxDecoration(
                      color: AppDomainColors.buy,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Text(
                    'Signalstrading',
                    style: TextStyle(
                      color: semantic.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              Text(
                'Señales en tiempo real',
                style: TextStyle(
                  color: semantic.textTertiary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Botón de notificaciones
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: semantic.card,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: semantic.borderSubtle, width: 0.5),
            ),
            child: Icon(
              Icons.notifications_outlined,
              size: 18,
              color: semantic.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Filtros de mercado
// ─────────────────────────────────────────────────────────────

class _MarketFilterRow extends StatelessWidget {
  final SignalMarket? selected;
  final ValueChanged<SignalMarket?> onSelect;
  final AppSemanticColors semantic;

  const _MarketFilterRow({
    required this.selected,
    required this.onSelect,
    required this.semantic,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        children: [
          _FilterChip(
            label: 'Todos',
            isSelected: selected == null,
            onTap: () => onSelect(null),
            semantic: semantic,
          ),
          const SizedBox(width: 6),
          _FilterChip(
            label: 'Crypto',
            isSelected: selected == SignalMarket.crypto,
            onTap: () => onSelect(SignalMarket.crypto),
            semantic: semantic,
          ),
          const SizedBox(width: 6),
          _FilterChip(
            label: 'Forex',
            isSelected: selected == SignalMarket.forex,
            onTap: () => onSelect(SignalMarket.forex),
            semantic: semantic,
          ),
          const SizedBox(width: 6),
          _FilterChip(
            label: 'Acciones',
            isSelected: selected == SignalMarket.stocks,
            onTap: () => onSelect(SignalMarket.stocks),
            semantic: semantic,
          ),
          const SizedBox(width: 6),
          _FilterChip(
            label: 'Índices',
            isSelected: selected == SignalMarket.indices,
            onTap: () => onSelect(SignalMarket.indices),
            semantic: semantic,
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final AppSemanticColors semantic;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.semantic,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppDomainColors.buyDim : semantic.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppDomainColors.buyBorder
                : semantic.borderSubtle,
            width: 0.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppDomainColors.buy : semantic.textSecondary,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Stats header — datos 100% reales, calculados desde Firestore
// ─────────────────────────────────────────────────────────────

class _StatsHeader extends StatelessWidget {
  final double totalPips;
  final double? winRate;
  final AppSemanticColors semantic;

  const _StatsHeader({
    required this.totalPips,
    required this.winRate,
    required this.semantic,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = totalPips >= 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'ESTA SEMANA',
              value: '${isPositive ? '+' : ''}${totalPips.toStringAsFixed(1)}%',
              valueColor: isPositive ? AppDomainColors.buy : AppDomainColors.sell,
              semantic: semantic,
            ),
          ),
          const SizedBox(width: 8),
          if (winRate != null)
            Expanded(
              child: _StatCard(
                label: 'TASA DE ÉXITO',
                value: '${winRate!.toStringAsFixed(0)}%',
                valueColor: semantic.textPrimary,
                semantic: semantic,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final AppSemanticColors semantic;

  const _StatCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.semantic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: semantic.card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: semantic.borderSubtle, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: semantic.textTertiary,
              fontSize: 9,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Shimmer loading — skeleton de cards
// ─────────────────────────────────────────────────────────────

class _ShimmerLoading extends StatelessWidget {
  const _ShimmerLoading();

  @override
  Widget build(BuildContext context) {
    final semantic = Theme.of(context).extension<AppSemanticColors>()!;

    return Shimmer.fromColors(
      baseColor: semantic.card,
      highlightColor: semantic.surfaceHover,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, _) => _SkeletonCard(semantic: semantic),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final AppSemanticColors semantic;
  const _SkeletonCard({required this.semantic});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: semantic.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: semantic.borderSubtle, width: 0.5),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Bone(width: 32, height: 32, radius: 8),
              const SizedBox(width: 9),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bone(width: 80, height: 12, radius: 4),
                  const SizedBox(height: 4),
                  _Bone(width: 50, height: 9, radius: 3),
                ],
              ),
              const Spacer(),
              _Bone(width: 30, height: 18, radius: 4),
              const SizedBox(width: 4),
              _Bone(width: 36, height: 18, radius: 4),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _Bone(width: double.infinity, height: 36, radius: 7)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _Bone(width: double.infinity, height: 26, radius: 5)),
              const SizedBox(width: 4),
              Expanded(child: _Bone(width: double.infinity, height: 26, radius: 5)),
              const SizedBox(width: 4),
              Expanded(child: _Bone(width: double.infinity, height: 26, radius: 5)),
            ],
          ),
          const SizedBox(height: 8),
          _Bone(width: double.infinity, height: 3, radius: 2),
          const SizedBox(height: 8),
          Row(
            children: [
              _Bone(width: 6, height: 6, radius: 3),
              const SizedBox(width: 5),
              _Bone(width: 80, height: 9, radius: 3),
              const Spacer(),
              _Bone(width: 60, height: 9, radius: 3),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bone extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _Bone({
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white, // shimmer override con baseColor
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Estados vacío y error
// ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final AppSemanticColors semantic;
  const _EmptyState({required this.semantic});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.show_chart_rounded,
            size: 48,
            color: semantic.textTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            'Sin señales activas',
            style: TextStyle(
              color: semantic.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Nuevas señales aparecerán aquí',
            style: TextStyle(
              color: semantic.textTertiary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final AppSemanticColors semantic;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.semantic,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 40,
              color: AppDomainColors.sell,
            ),
            const SizedBox(height: 12),
            Text(
              'Error cargando señales',
              style: TextStyle(
                color: semantic.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: TextStyle(
                color: semantic.textTertiary,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppDomainColors.buyDim,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppDomainColors.buyBorder, width: 0.5),
                ),
                child: const Text(
                  'Reintentar',
                  style: TextStyle(
                    color: AppDomainColors.buy,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
