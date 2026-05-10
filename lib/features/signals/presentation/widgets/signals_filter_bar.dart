// lib/features/signals/presentation/widgets/signals_filter_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/signal_entity.dart';
import '../providers/signals_providers.dart';

/// Barra de filtros con tabs de mercado y chips de estado.
/// Diseño enterprise: tabs con indicador deslizante + chips secundarios.
class SignalsFilterBar extends ConsumerWidget {
  const SignalsFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // ── Market Tabs ────────────────────────────────────
        const _MarketTabs(),
        const SizedBox(height: 8),
        // ── Status Chips ───────────────────────────────────
        const _StatusChips(),
        const SizedBox(height: 4),
        // ── Divider sutil ──────────────────────────────────
        Divider(
          height: 1,
          color: Colors.white.withValues(alpha: 0.07),
        ),
      ],
    );
  }
}

// ─── Market Tabs ──────────────────────────────────────────────────────────────

class _MarketTabs extends ConsumerWidget {
  const _MarketTabs();

  static const _tabs = [
    _TabItem(label: 'Todos', icon: Icons.grid_view_rounded, market: null),
    _TabItem(label: 'Crypto', icon: Icons.currency_bitcoin, market: SignalMarket.crypto),
    _TabItem(label: 'Forex', icon: Icons.currency_exchange, market: SignalMarket.forex),
    _TabItem(label: 'Stocks', icon: Icons.show_chart, market: SignalMarket.stocks),
    _TabItem(label: 'Indices', icon: Icons.account_balance_rounded, market: SignalMarket.indices),
    _TabItem(label: 'Commodities', icon: Icons.oil_barrel, market: SignalMarket.commodities),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeMarketTabProvider);

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final tab = _tabs[i];
          final isSelected = active == tab.market;
          return _MarketTabChip(
            item: tab,
            isSelected: isSelected,
            onTap: () =>
                ref.read(activeMarketTabProvider.notifier).select(tab.market),
          );
        },
      ),
    );
  }
}

class _TabItem {
  final String label;
  final IconData icon;
  final SignalMarket? market;
  const _TabItem({required this.label, required this.icon, required this.market});
}

class _MarketTabChip extends StatelessWidget {
  final _TabItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _MarketTabChip({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  // Color por mercado
  Color get _accentColor => switch (item.market) {
        SignalMarket.crypto => const Color(0xFFF7931A),   // Bitcoin orange
        SignalMarket.forex => const Color(0xFF2196F3),    // Blue
        SignalMarket.stocks => const Color(0xFF00E676),   // Green
        SignalMarket.indices => const Color(0xFF9E9E9E),  // Grey/Indices
        SignalMarket.commodities => const Color(0xFFFFD700), // Gold
        null => const Color(0xFF6C63FF),                  // Purple (todos)
      };

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
          decoration: BoxDecoration(
            color: isSelected
                ? _accentColor.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? _accentColor.withValues(alpha: 0.6)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.icon,
                size: 14,
                color: isSelected ? _accentColor : Colors.white38,
              ),
              const SizedBox(width: 5),
              Text(
                item.label,
                style: TextStyle(
                  color: isSelected ? _accentColor : Colors.white38,
                  fontSize: 12.5,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Status Chips (fila secundaria) ──────────────────────────────────────────

class _StatusChips extends ConsumerWidget {
  const _StatusChips();

  static const _filters = [
    _StatusFilter(label: 'Activas', icon: '🟢', status: SignalStatus.active),
    _StatusFilter(label: 'Pendientes', icon: '⏳', status: SignalStatus.pending),
    _StatusFilter(label: 'Cerradas', icon: '🏁', status: SignalStatus.fullTarget),
    _StatusFilter(label: 'SL', icon: '🔴', status: SignalStatus.stopLoss),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(signalsFilterProvider);
    final notifier = ref.read(signalsFilterProvider.notifier);

    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final f = _filters[i];
          final isActive = currentFilter.status == f.status;
          return GestureDetector(
            onTap: () => notifier.setStatus(isActive ? null : f.status),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isActive
                      ? Colors.white30
                      : Colors.white.withValues(alpha: 0.08),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(f.icon, style: const TextStyle(fontSize: 10)),
                  const SizedBox(width: 4),
                  Text(
                    f.label,
                    style: TextStyle(
                      color: isActive ? Colors.white : Colors.white38,
                      fontSize: 11,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusFilter {
  final String label;
  final String icon;
  final SignalStatus status;
  const _StatusFilter({
    required this.label,
    required this.icon,
    required this.status,
  });
}
