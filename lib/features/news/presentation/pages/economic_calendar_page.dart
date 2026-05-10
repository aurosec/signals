// lib/features/news/presentation/pages/economic_calendar_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/market_providers.dart';
import '../../domain/entities/economic_event_entity.dart';

class EconomicCalendarPage extends ConsumerWidget {
  const EconomicCalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(weekEventsProvider);
    final activeFilter = ref.watch(calendarImpactFilterProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        elevation: 0,
        title: const Text(
          'Calendario Económico',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
        ),
        actions: [
          _ImpactFilterMenu(
            activeFilter: activeFilter,
            onChanged: (val) => ref.read(calendarImpactFilterProvider.notifier).setFilter(val),
          ),
        ],
      ),
      body: eventsAsync.when(
        data: (events) {
          final filteredEvents = activeFilter == null 
              ? events 
              : events.where((e) => e.impact == activeFilter).toList();

          if (filteredEvents.isEmpty) {
            return const _EmptyEvents();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredEvents.length,
            itemBuilder: (context, index) {
              final event = filteredEvents[index];
              return _EventCard(event: event);
            },
          );
        },
        loading: () => const _LoadingState(),
        error: (e, _) => _ErrorState(onRetry: () => ref.invalidate(weekEventsProvider)),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EconomicEventEntity event;
  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('EEE, d MMM');
    final isHigh = event.impact == ImpactLevel.high;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHigh 
              ? Colors.redAccent.withValues(alpha: 0.2) 
              : Colors.white.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                event.countryFlag,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(width: 8),
              Text(
                event.currency,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              _ImpactBadge(impact: event.impact),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            event.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _InfoChip(
                icon: Icons.access_time_rounded,
                label: '${timeFormat.format(event.scheduledAt)} (${dateFormat.format(event.scheduledAt)})',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _DataPoint(label: 'ACTUAL', value: event.actual ?? '--', color: Colors.white),
              _DataPoint(label: 'PREVISIÓN', value: event.forecast ?? '--'),
              _DataPoint(label: 'ANTERIOR', value: event.previous ?? '--'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DataPoint extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _DataPoint({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.3),
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color ?? Colors.white.withValues(alpha: 0.7),
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ImpactBadge extends StatelessWidget {
  final ImpactLevel impact;
  const _ImpactBadge({required this.impact});

  @override
  Widget build(BuildContext context) {
    final color = switch (impact) {
      ImpactLevel.high => Colors.redAccent,
      ImpactLevel.medium => Colors.orangeAccent,
      ImpactLevel.low => Colors.greenAccent,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        impact.name.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.4)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImpactFilterMenu extends StatelessWidget {
  final ImpactLevel? activeFilter;
  final Function(ImpactLevel?) onChanged;

  const _ImpactFilterMenu({required this.activeFilter, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ImpactLevel?>(
      icon: Icon(
        Icons.filter_list_rounded,
        color: activeFilter != null ? Colors.orangeAccent : Colors.white70,
      ),
      onSelected: onChanged,
      itemBuilder: (context) => [
        const PopupMenuItem(value: null, child: Text('Todos los Impactos')),
        const PopupMenuItem(value: ImpactLevel.high, child: Text('Alto Impacto 🔴')),
        const PopupMenuItem(value: ImpactLevel.medium, child: Text('Medio Impacto 🟡')),
        const PopupMenuItem(value: ImpactLevel.low, child: Text('Bajo Impacto 🟢')),
      ],
    );
  }
}

class _EmptyEvents extends StatelessWidget {
  const _EmptyEvents();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('No hay eventos para los filtros seleccionados', 
        style: TextStyle(color: Colors.white38)),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();
  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(color: Colors.orangeAccent));
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Error al cargar calendario', style: TextStyle(color: Colors.white54)),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}
