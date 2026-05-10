// lib/features/news/presentation/widgets/context_alert_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/market_providers.dart';
import '../../domain/entities/contextual_alert_entity.dart';

class ContextAlertWidget extends ConsumerWidget {
  final String signalId;
  const ContextAlertWidget({super.key, required this.signalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Buscamos si hay alguna alerta activa para esta señal
    final alertsAsync = ref.watch(contextAlertsProvider(minutes: 120)); // Ver 2h al futuro

    return alertsAsync.when(
      data: (alerts) {
        // Filtrar alertas para esta señal específica
        final signalAlerts = alerts.where((a) => a.signalId == signalId).toList();
        if (signalAlerts.isEmpty) return const SizedBox.shrink();

        final alert = signalAlerts.first; // Tomar la más relevante

        return _AlertContent(alert: alert);
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _AlertContent extends StatelessWidget {
  final ContextualAlertEntity alert;
  const _AlertContent({required this.alert});

  @override
  Widget build(BuildContext context) {
    final color = Color(alert.riskColorValue);
    final isUrgent = alert.isUrgent;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isUrgent ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  alert.headline,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            alert.detail,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    alert.recommendation,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
