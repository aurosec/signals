// ═══════════════════════════════════════════════════════════════
// lib/features/splash/debug_banner.dart
// 
// Widget de diagnóstico para desarrollo: muestra estado de Firebase, flavor, etc.
// Se auto-elimina en producción mediante kDebugMode
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../bootstrap/flavor_config.dart';
import '../../core/ui/theme/app_colors.dart';

/// Banner de debug que muestra información del entorno actual
/// Usar solo dentro de: if (kDebugMode) DebugBanner()
class DebugBanner extends StatelessWidget {
  final bool showFirebaseStatus;
  
  const DebugBanner({
    super.key,
    this.showFirebaseStatus = true,
  });

  @override
  Widget build(BuildContext context) {
    final config = FlavorConfig.current;
    final isFirebaseReady = Firebase.apps.isNotEmpty;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _getBackgroundColor(config, isFirebaseReady),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _getBorderColor(config, isFirebaseReady),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con nombre del flavor
          Row(
            children: [
              _buildStatusIcon(config.isProduction),
              const SizedBox(width: 8),
              Text(
                config.name.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _getHeaderColor(config),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 6),
          
          // Detalles del entorno
          if (showFirebaseStatus) ...[
            _buildDetailRow(
              'Firebase',
              isFirebaseReady ? 'Conectado' : 'No disponible',
              isFirebaseReady ? AppSystemColors.success : AppSystemColors.error,
            ),
            const SizedBox(height: 4),
          ],
          
          _buildDetailRow(
            'Analytics',
            config.enableAnalytics ? 'ON' : 'OFF',
            config.enableAnalytics ? AppDomainColors.buy : AppSystemColors.neutral600,
          ),
          const SizedBox(height: 4),
          
          _buildDetailRow(
            'Crashlytics',
            config.enableCrashReporting ? 'ON' : 'OFF',
            config.enableCrashReporting ? AppDomainColors.buy : AppSystemColors.neutral600,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIcon(bool isProd) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isProd ? AppDomainColors.vipGold : AppSystemColors.primary,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(
        isProd ? Icons.shield : Icons.bug_report,
        size: 12,
        color: Colors.black,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 10,
            color: AppSystemColors.neutral600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Color _getBackgroundColor(FlavorConfig config, bool firebaseReady) {
    if (!firebaseReady && !config.isProduction) {
      return AppSystemColors.error.withValues(alpha: 0.15);
    }
    return AppSystemColors.neutral100; // cardElevated
  }

  Color _getBorderColor(FlavorConfig config, bool firebaseReady) {
    if (!firebaseReady && !config.isProduction) {
      return AppSystemColors.error.withValues(alpha: 0.4);
    }
    return AppSystemColors.neutral400; // borderMid
  }

  Color _getHeaderColor(FlavorConfig config) {
    if (config.isProduction) return AppDomainColors.vipGold;
    if (config.flavor == AppFlavor.staging) return AppDomainColors.pending;
    return AppSystemColors.primary;
  }
}

/// Widget que verifica Firebase y muestra estado (más simple que DebugBanner)
class FirebaseStatusChip extends StatelessWidget {
  const FirebaseStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final isReady = Firebase.apps.isNotEmpty;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isReady 
          ? AppDomainColors.buy.withValues(alpha: 0.12) 
          : AppSystemColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isReady 
            ? AppDomainColors.buy.withValues(alpha: 0.4) 
            : AppSystemColors.error.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isReady ? Icons.check_circle : Icons.error_outline,
            size: 14,
            color: isReady ? AppDomainColors.buy : AppSystemColors.error,
          ),
          const SizedBox(width: 6),
          Text(
            isReady ? 'Firebase OK' : 'Firebase offline',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isReady ? AppDomainColors.buy : AppSystemColors.error,
            ),
          ),
        ],
      ),
    );
  }
}
