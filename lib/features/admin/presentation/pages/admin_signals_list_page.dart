// lib/features/admin/presentation/pages/admin_signals_list_page.dart
//
// Lista de señales del admin con filtros de estado y mercado.
// Cada señal tiene botones de acción rápida sin entrar al detalle.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/admin_entities.dart';
import '../providers/admin_providers.dart';

class AdminSignalsListPage extends ConsumerStatefulWidget {
  const AdminSignalsListPage({super.key});

  @override
  ConsumerState<AdminSignalsListPage> createState() =>
      _AdminSignalsListPageState();
}

class _AdminSignalsListPageState extends ConsumerState<AdminSignalsListPage> {
  String? _statusFilter;
  String? _marketFilter;

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(adminSignalsListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        title: const Text('Señales',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white70, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: Color(0xFF6C63FF)),
            tooltip: 'Nueva señal',
            onPressed: () => context.pushNamed('admin_signal_create'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(
            statusFilter: _statusFilter,
            marketFilter: _marketFilter,
            onStatusChanged: (v) {
              setState(() => _statusFilter = v);
              ref.read(adminSignalsFilterProvider.notifier)
                  .setStatus(v);
            },
            onMarketChanged: (v) {
              setState(() => _marketFilter = v);
              ref.read(adminSignalsFilterProvider.notifier)
                  .setMarket(v);
            },
          ),
          Expanded(
            child: listAsync.when(
              data: (list) => list.data.isEmpty
                  ? _EmptyState(onCreateTap: () =>
                      context.pushNamed('admin_signal_create'))
                  : _SignalsList(signals: list.data, total: list.total),
              loading: () => const Center(
                child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
              ),
              error: (e, _) => _ErrorState(
                message: e.toString(),
                onRetry: () => ref.invalidate(adminSignalsListProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Filter Bar ───────────────────────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  final String? statusFilter;
  final String? marketFilter;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<String?> onMarketChanged;

  static const _statuses = [
    ('Todas', null),
    ('Activas', 'active'),
    ('Pendientes', 'pending'),
    ('Ganadoras', 'closedProfit'),
    ('SL Hit', 'closedLoss'),
  ];

  static const _markets = [
    ('Todos', null),
    ('Crypto', 'crypto'),
    ('Forex', 'forex'),
    ('Stocks', 'stocks'),
    ('Índices', 'indices'),
  ];

  const _FilterBar({
    required this.statusFilter,
    required this.marketFilter,
    required this.onStatusChanged,
    required this.onMarketChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Estado
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _statuses.map((s) {
              final isSelected = statusFilter == s.$2;
              return _FilterChip(
                label: s.$1,
                isSelected: isSelected,
                onTap: () => onStatusChanged(isSelected ? null : s.$2),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        // Mercado
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _markets.map((m) {
              final isSelected = marketFilter == m.$2;
              return _FilterChip(
                label: m.$1,
                isSelected: isSelected,
                onTap: () => onMarketChanged(isSelected ? null : m.$2),
                color: const Color(0xFF00BCD4),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Divider(height: 1, color: Colors.white.withValues(alpha: 0.07)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color = const Color(0xFF6C63FF),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Text(label,
            style: TextStyle(
              color: isSelected ? color : Colors.white38,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
            )),
      ),
    );
  }
}

// ─── Lista ────────────────────────────────────────────────────────────────────

class _SignalsList extends StatelessWidget {
  final List<RecentSignal> signals;
  final int total;
  const _SignalsList({required this.signals, required this.total});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: signals.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _AdminSignalTile(signal: signals[i]),
    );
  }
}

class _AdminSignalTile extends ConsumerWidget {
  final RecentSignal signal;
  const _AdminSignalTile({required this.signal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBuy = signal.direction == 'buy';
    final dirColor = isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252);
    final isActive = ['active', 'tp1Hit', 'tp2Hit', 'tp3Hit', 'pending']
        .contains(signal.status);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Dirección
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: dirColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isBuy ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  color: dirColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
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
                                fontSize: 15)),
                        if (signal.isVip) ...[
                          const SizedBox(width: 6),
                          _VipBadge(),
                        ],
                      ],
                    ),
                    Text(
                      '${signal.market.toUpperCase()} · ${DateFormat('dd MMM HH:mm').format(signal.createdAt)}',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35), fontSize: 11),
                    ),
                  ],
                ),
              ),
              _StatusPill(status: signal.status),
            ],
          ),
          // Botones de acción — solo para señales activas
          if (isActive) ...[
            const SizedBox(height: 12),
            Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                _QuickActionBtn(
                  label: 'Editar',
                  icon: Icons.edit_outlined,
                  color: const Color(0xFF6C63FF),
                  onTap: () => context.pushNamed(
                    'admin_signal_edit',
                    pathParameters: {'id': signal.id},
                  ),
                ),
                const SizedBox(width: 8),
                if (signal.status == 'pending')
                  _QuickActionBtn(
                    label: 'Activar',
                    icon: Icons.play_arrow_rounded,
                    color: const Color(0xFF00E676),
                    onTap: () {
                      ref
                          .read(adminSignalOperationProvider.notifier)
                          .activateSignal(signal.id, expectedVersion: signal.version);
                    },
                  ),
                const Spacer(),
                _QuickActionBtn(
                  label: 'Cancelar',
                  icon: Icons.cancel_outlined,
                  color: const Color(0xFFFF5252),
                  onTap: () => _confirmCancel(context, ref, signal.id, signal.pair),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _confirmCancel(
    BuildContext context,
    WidgetRef ref,
    String id,
    String pair,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF131722),
        title: Text('¿Cancelar $pair?',
            style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('No')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5252)),
            onPressed: () {
              Navigator.pop(context);
              ref
                  .read(adminSignalOperationProvider.notifier)
                  .cancelSignal(id, expectedVersion: 0);
            },
            child: const Text('Sí', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _QuickActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _VipBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFA000)]),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text('VIP',
          style: TextStyle(
              color: Colors.black,
              fontSize: 8,
              fontWeight: FontWeight.w900)),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'active'       => ('ACTIVA', const Color(0xFF00E676)),
      'pending'      => ('PENDIENTE', Colors.orange),
      'tp1Hit'       => ('TP1 ✓', const Color(0xFF00E676)),
      'tp2Hit'       => ('TP2 ✓', const Color(0xFF00E676)),
      'tp3Hit'       => ('TP3 ✓', const Color(0xFF00E676)),
      'fullTarget'   => ('✓ WIN', const Color(0xFF00E676)),
      'closedProfit' => ('✓ WIN', const Color(0xFF00E676)),
      'closedLoss'   => ('SL HIT', const Color(0xFFFF5252)),
      'stopLoss'     => ('SL HIT', const Color(0xFFFF5252)),
      'cancelled'    => ('CANCELADA', Colors.grey),
      'expired'      => ('EXPIRADA', Colors.grey),
      _              => (status.toUpperCase(), Colors.white38),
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

// ─── States ───────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreateTap;
  const _EmptyState({required this.onCreateTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📡', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 20),
          const Text('Sin señales',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Crea la primera señal para tus usuarios',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4), fontSize: 13)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onCreateTap,
            style: ElevatedButton.styleFrom(
               backgroundColor: const Color(0xFF6C63FF),
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Nueva señal',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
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
