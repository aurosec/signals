import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/admin_providers.dart';
import '../../domain/entities/admin_entities.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AdminHeader(),
            Expanded(
              child: statsAsync.when(
                data: (stats) => _DashboardContent(stats: stats),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
                ),
                error: (e, _) => _ErrorState(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(dashboardStatsProvider),
                ),
              ),
            ),
          ],
        ),
      ),
      // FAB para crear nueva señal
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/signals/create'),
        backgroundColor: const Color(0xFF6C63FF),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nueva señal',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _AdminHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Panel Admin',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
              Text('Dashboard de control',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4), fontSize: 13)),
            ],
          ),
          const Spacer(),
          // Tabs rápidas
          _QuickNavChip(label: 'Señales', route: '/admin/signals'),
          const SizedBox(width: 8),
          _QuickNavChip(label: 'Usuarios', route: '/admin/users'),
        ],
      ),
    );
  }
}

class _QuickNavChip extends StatelessWidget {
  final String label;
  final String route;
  const _QuickNavChip({required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardStats stats;
  const _DashboardContent({required this.stats});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: const Color(0xFF6C63FF),
      backgroundColor: const Color(0xFF131722),
      onRefresh: () async {},
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
        children: [
          // ── KPIs Row ────────────────────────────────────────
          Row(
            children: [
              Expanded(child: _KpiCard(
                label: 'Activas',
                value: '${stats.signals.active}',
                icon: Icons.show_chart,
                color: const Color(0xFF00E676),
              )),
              const SizedBox(width: 10),
              Expanded(child: _KpiCard(
                label: 'Win Rate',
                value: '${stats.signals.winRate}%',
                icon: Icons.emoji_events_rounded,
                color: const Color(0xFFFFD700),
              )),
              const SizedBox(width: 10),
              Expanded(child: _KpiCard(
                label: 'Usuarios VIP',
                value: '${stats.users.vip}',
                icon: Icons.workspace_premium,
                color: const Color(0xFF6C63FF),
              )),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(child: _KpiCard(
                label: 'Cerradas hoy',
                value: '${stats.signals.closedToday}',
                icon: Icons.check_circle_outline,
                color: Colors.white54,
              )),
              const SizedBox(width: 10),
              Expanded(child: _KpiCard(
                label: 'R:R promedio',
                value: '1:${stats.signals.avgRR.toStringAsFixed(1)}',
                icon: Icons.balance,
                color: const Color(0xFF2196F3),
              )),
              const SizedBox(width: 10),
              Expanded(child: _KpiCard(
                label: 'Nuevos/semana',
                value: '+${stats.users.newThisWeek}',
                icon: Icons.person_add_outlined,
                color: const Color(0xFF00BCD4),
              )),
            ],
          ),

          const SizedBox(height: 24),

          // ── Señales recientes ────────────────────────────────
          _SectionTitle(title: 'Señales recientes'),
          const SizedBox(height: 12),
          ...stats.recentSignals.map(
            (s) => _RecentSignalTile(signal: s),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 10),
          Text(value,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _RecentSignalTile extends StatelessWidget {
  final RecentSignal signal;
  const _RecentSignalTile({required this.signal});

  @override
  Widget build(BuildContext context) {
    final isBuy = signal.direction == 'buy';
    final dirColor = isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252);

    return GestureDetector(
      onTap: () => context.push('/admin/signals/${signal.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF131722),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            // Dirección
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: dirColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isBuy ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                color: dirColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(signal.pair,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
                      if (signal.isVip) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [
                              Color(0xFFFFD700),
                              Color(0xFFFFA000)
                            ]),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('VIP',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w900)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('dd MMM · HH:mm').format(signal.createdAt),
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.35),
                        fontSize: 11),
                  ),
                ],
              ),
            ),
            // Status + resultado
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _StatusPill(status: signal.status),
                if (signal.result != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    '${signal.result! >= 0 ? '+' : ''}${signal.result!.toStringAsFixed(2)}%',
                    style: TextStyle(
                      color: signal.result! >= 0
                          ? const Color(0xFF00E676)
                          : const Color(0xFFFF5252),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'active' => ('ACTIVA', const Color(0xFF00E676)),
      'pending' => ('PENDIENTE', Colors.orange),
      'tp1Hit' || 'tp2Hit' || 'tp3Hit' => ('TP ✓', const Color(0xFF00E676)),
      'fullTarget' || 'closedProfit' => ('✓ WIN', const Color(0xFF00E676)),
      'closedLoss' || 'stopLoss' => ('SL HIT', const Color(0xFFFF5252)),
      'cancelled' => ('CANCELADA', Colors.grey),
      _ => (status.toUpperCase(), Colors.white38),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5)),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
                color: const Color(0xFF6C63FF),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(title,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5)),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFFF5252), size: 40),
          const SizedBox(height: 16),
          Text(message,
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}
