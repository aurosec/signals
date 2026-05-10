// lib/features/signals/presentation/pages/signals_list_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../router/names.dart' show RouteNames;

import '../../../../core/ui/theme/app_colors.dart';
import '../../domain/entities/signal_entity.dart';
import '../providers/signals_providers.dart';
import '../widgets/signal_card.dart';
import '../widgets/signal_card_skeleton.dart';
import '../widgets/signals_filter_bar.dart';
import '../widgets/signals_states.dart';
import '../widgets/live_indicator.dart';

class SignalsListPage extends ConsumerStatefulWidget {
  const SignalsListPage({super.key});

  @override
  ConsumerState<SignalsListPage> createState() => _SignalsListPageState();
}

class _SignalsListPageState extends ConsumerState<SignalsListPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signalsAsync = ref.watch(signalsStreamProvider);
    final isVip = ref.watch(isUserVipProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ───────────────────────────────────────
            _SignalsHeader(isVip: isVip),

            // ── Filter Bar ───────────────────────────────────
            const SignalsFilterBar(),

            // ── Content ──────────────────────────────────────
            Expanded(
              child: signalsAsync.when(
                data: (result) => result.fold(
                  // Error del repositorio
                  (failure) => SignalsErrorState(
                    failure: failure,
                    onRetry: () => ref.invalidate(signalsStreamProvider),
                  ),
                  // Éxito
                  (signals) {
                    if (signals.isEmpty) return const SignalsEmptyState();

                    _fadeController.forward();

                    return FadeTransition(
                      opacity: _fadeController,
                      child: _SignalsList(signals: signals, isVip: isVip),
                    );
                  },
                ),
                // Cargando — skeleton loading
                loading: () => const _SignalsSkeletonList(),
                // Error del stream (ej: no internet)
                error: (error, _) => SignalsErrorState(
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

// ─── Header ──────────────────────────────────────────────────────────────────

class _SignalsHeader extends StatelessWidget {
  final bool isVip;
  const _SignalsHeader({required this.isVip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Título
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Señales',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                ),
                const SizedBox(height: 2),
                const LiveIndicator(),
              ],
            ),
          ),
          // Badge VIP
          if (isVip)
            _VipBadge()
          else
            _UpgradeButton(),
          const SizedBox(width: 8),
          // Botón Calendario
          IconButton(
            onPressed: () => context.pushNamed(RouteNames.calendar),
            icon: const Icon(Icons.calendar_month_outlined, color: Colors.white70),
            tooltip: 'Calendario Económico',
          ),
        ],
      ),
    );
  }
}

class _VipBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.workspace_premium, size: 14, color: Colors.black),
          const SizedBox(width: 4),
          Text(
            'VIP',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
          ),
        ],
      ),
    );
  }
}

class _UpgradeButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/paywall'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 13, color: AppColors.gold),
            const SizedBox(width: 4),
            Text(
              'Upgrade',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Lista de señales ─────────────────────────────────────────────────────────

class _SignalsList extends StatelessWidget {
  final List<SignalEntity> signals;
  final bool isVip;

  const _SignalsList({required this.signals, required this.isVip});

  @override
  Widget build(BuildContext context) {
    // Separar activas de cerradas para mostrar secciones
    final active = signals.where((s) => !s.isClosed).toList();
    final closed = signals.where((s) => s.isClosed).toList();

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () async {
        // El stream se actualiza solo; esto es solo feedback visual
        await Future.delayed(const Duration(milliseconds: 800));
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ── Señales activas ─────────────────────────────
          if (active.isNotEmpty) ...[
            _SectionHeader(
              title: 'En Curso',
              count: active.length,
              color: AppColors.success,
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: active.length,
                itemBuilder: (context, i) => SignalCard(
                  signal: active[i],
                  isVip: isVip,
                ),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
              ),
            ),
          ],

          // ── Señales cerradas ────────────────────────────
          if (closed.isNotEmpty) ...[
            _SectionHeader(
              title: 'Historial Reciente',
              count: closed.length,
              color: AppColors.textSecondary,
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: closed.length,
                itemBuilder: (context, i) => SignalCard(
                  signal: closed[i],
                  isVip: isVip,
                  isHistorical: true,
                ),
                separatorBuilder: (_, _) => const SizedBox(height: 10),
              ),
            ),
          ],

          // ── Bottom padding ──────────────────────────────
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Skeleton Loading ─────────────────────────────────────────────────────────

class _SignalsSkeletonList extends StatelessWidget {
  const _SignalsSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
      itemCount: 5,
      itemBuilder: (_, _) => const SignalCardSkeleton(),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
    );
  }
}
