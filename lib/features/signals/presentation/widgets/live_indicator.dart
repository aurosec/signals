// lib/features/signals/presentation/widgets/live_indicator.dart

import 'package:flutter/material.dart';

/// Indicador animado "LIVE" con pulso que señala datos en tiempo real.
/// Usa solo AnimationController interno — sin dependencias externas.
class LiveIndicator extends StatefulWidget {
  final double dotSize;
  final double fontSize;

  const LiveIndicator({
    super.key,
    this.dotSize = 7,
    this.fontSize = 11,
  });

  @override
  State<LiveIndicator> createState() => _LiveIndicatorState();
}

class _LiveIndicatorState extends State<LiveIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;

  static const _liveColor = Color(0xFF00E676); // Verde neón

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _pulseScale = Tween<double>(begin: 1.0, end: 2.4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _pulseOpacity = Tween<double>(begin: 0.7, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Dot con anillo de pulso ──────────────────────
        SizedBox(
          width: widget.dotSize * 2.8,
          height: widget.dotSize * 2.8,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Anillo exterior animado
              AnimatedBuilder(
                animation: _controller,
                builder: (_, _) => Transform.scale(
                  scale: _pulseScale.value,
                  child: Opacity(
                    opacity: _pulseOpacity.value,
                    child: Container(
                      width: widget.dotSize,
                      height: widget.dotSize,
                      decoration: const BoxDecoration(
                        color: _liveColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
              // Dot central fijo
              Container(
                width: widget.dotSize,
                height: widget.dotSize,
                decoration: BoxDecoration(
                  color: _liveColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _liveColor.withValues(alpha: 0.5),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        // ── Texto "EN VIVO" ──────────────────────────────
        Text(
          'EN VIVO',
          style: TextStyle(
            color: _liveColor,
            fontSize: widget.fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}
