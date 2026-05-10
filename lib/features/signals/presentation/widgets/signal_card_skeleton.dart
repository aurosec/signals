// lib/features/signals/presentation/widgets/signal_card_skeleton.dart

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton de la SignalCard para el estado de carga.
/// Replica exactamente la estructura visual de SignalCard con shimmer.
class SignalCardSkeleton extends StatelessWidget {
  const SignalCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2132),
      highlightColor: const Color(0xFF2A2F4A),
      period: const Duration(milliseconds: 1400),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF131722),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.06),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header skeleton ─────────────────────────────
              Row(
                children: [
                  // Market icon placeholder
                  const _SkeletonBox(width: 40, height: 40, radius: 12),
                  const SizedBox(width: 10),
                  // Pair + timeframe
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SkeletonBox(width: 100, height: 16, radius: 6),
                        SizedBox(height: 5),
                        _SkeletonBox(width: 40, height: 11, radius: 4),
                      ],
                    ),
                  ),
                  // Direction badge
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _SkeletonBox(width: 72, height: 24, radius: 6),
                      SizedBox(height: 4),
                      _SkeletonBox(width: 50, height: 12, radius: 4),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Price row skeleton ──────────────────────────
              const Row(
                children: [
                  _PriceCellSkeleton(),
                  SizedBox(width: 20),
                  _PriceCellSkeleton(),
                  Spacer(),
                  _PriceCellSkeleton(labelWidth: 24),
                ],
              ),

              const SizedBox(height: 16),

              // ── TP chips skeleton ───────────────────────────
              const _SkeletonBox(width: 80, height: 10, radius: 4),
              const SizedBox(height: 8),
              Row(
                children: List.generate(
                  3,
                  (i) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i < 2 ? 6 : 0),
                      child: const _SkeletonBox(height: 58, radius: 8),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ── Progress bar skeleton ───────────────────────
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SkeletonBox(width: 70, height: 9, radius: 4),
                  _SkeletonBox(width: 28, height: 9, radius: 4),
                ],
              ),
              const SizedBox(height: 6),
              const _SkeletonBox(height: 5, radius: 4),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Helper para la celda de precio en el skeleton ────────────────────────────

class _PriceCellSkeleton extends StatelessWidget {
  final double? labelWidth;
  const _PriceCellSkeleton({this.labelWidth});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SkeletonBox(width: labelWidth ?? 50, height: 9, radius: 4),
        const SizedBox(height: 4),
        _SkeletonBox(width: labelWidth != null ? 30 : 80, height: 14, radius: 5),
      ],
    );
  }
}

// ─── Caja de skeleton reutilizable ────────────────────────────────────────────

class _SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const _SkeletonBox({
    this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white, // Shimmer lo colorea
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
