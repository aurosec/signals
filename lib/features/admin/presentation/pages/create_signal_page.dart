// lib/features/admin/presentation/pages/create_signal_page.dart
//
// Formulario de creación de señal. El más crítico del admin panel.
// Valida en tiempo real, calcula R:R live, y envía al EventStore via API.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../features/signals/domain/entities/signal_entity.dart';
import '../providers/admin_providers.dart';

class CreateSignalPage extends ConsumerWidget {
  const CreateSignalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final submitState = ref.watch(adminCreateSignalProvider);

    // Navegar al dashboard cuando se crea con éxito
    ref.listen(adminCreateSignalProvider, (prev, next) {
      next.whenData((signalId) {
        if (signalId != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Señal creada: $signalId'),
              backgroundColor: const Color(0xFF00E676),
            ),
          );
          context.pop();
        }
      });
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        title: const Text('Nueva señal',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white70, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          _PreviewRRBadge(),
          const SizedBox(width: 12),
        ],
      ),
      body: const _SignalForm(),
      bottomNavigationBar: _SubmitBar(submitState: submitState),
    );
  }
}

// ─── R:R Preview Badge ────────────────────────────────────────────────────────

class _PreviewRRBadge extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(adminSignalFormProvider);
    final rr = form.calculatedRR;
    if (rr == 0) return const SizedBox.shrink();

    final color = rr >= 2
        ? const Color(0xFF00E676)
        : rr >= 1
            ? Colors.orange
            : const Color(0xFFFF5252);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        'R:R 1:${rr.toStringAsFixed(1)}',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── Form principal ───────────────────────────────────────────────────────────

class _SignalForm extends ConsumerWidget {
  const _SignalForm();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: const [
        _Section(title: 'Par y mercado', child: _PairMarketSection()),
        SizedBox(height: 16),
        _Section(title: 'Dirección y timeframe', child: _DirectionTimeframeSection()),
        SizedBox(height: 16),
        _Section(title: 'Niveles de precio', child: _PriceLevelsSection()),
        SizedBox(height: 16),
        _Section(title: 'Take Profits', child: _TakeProfitsSection()),
        SizedBox(height: 16),
        _Section(title: 'Configuración VIP', child: _VipSection()),
        SizedBox(height: 16),
        _Section(title: 'Análisis técnico', child: _AnalysisSection()),
        SizedBox(height: 16),
        _ValidationErrors(),
      ],
    );
  }
}

// ─── Sección: Par + Mercado ───────────────────────────────────────────────────

class _PairMarketSection extends ConsumerWidget {
  const _PairMarketSection();

  static const _popularPairs = [
    'BTC/USDT', 'ETH/USDT', 'EUR/USD', 'GBP/USD',
    'XAU/USD', 'NQ1!', 'SPX', 'BNB/USDT',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(adminSignalFormProvider.notifier);
    final form = ref.watch(adminSignalFormProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Campo de texto del par
        _AdminTextField(
          label: 'Par',
          hint: 'BTC/USDT, EUR/USD, XAU/USD...',
          initialValue: form.pair,
          textCapitalization: TextCapitalization.characters,
          onChanged: notifier.updatePair,
        ),
        const SizedBox(height: 10),
        // Pares populares como chips
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _popularPairs.map((pair) {
            final isSelected = form.pair == pair;
            return GestureDetector(
              onTap: () => notifier.updatePair(pair),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF6C63FF).withValues(alpha: 0.5)
                        : Colors.transparent,
                  ),
                ),
                child: Text(pair,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF6C63FF)
                          : Colors.white54,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    )),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        // Selector de mercado
        _SegmentedSelector<SignalMarket>(
          label: 'Mercado',
          options: const [
            _Option(value: SignalMarket.crypto, label: 'Crypto'),
            _Option(value: SignalMarket.forex, label: 'Forex'),
            _Option(value: SignalMarket.stocks, label: 'Stocks'),
            _Option(value: SignalMarket.commodities, label: 'Commodities'),
          ],
          selected: form.market,
          onSelect: notifier.updateMarket,
        ),
      ],
    );
  }
}

// ─── Sección: Dirección + Timeframe ──────────────────────────────────────────

class _DirectionTimeframeSection extends ConsumerWidget {
  const _DirectionTimeframeSection();

  static const _timeframes = [
    'm15', 'm30', 'h1', 'h4', 'h8', 'd1', 'w1'
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(adminSignalFormProvider.notifier);
    final form = ref.watch(adminSignalFormProvider);

    return Column(
      children: [
        // BUY / SELL toggle grande
        Row(
          children: [
            Expanded(
              child: _DirectionButton(
                label: 'COMPRA',
                icon: Icons.arrow_upward_rounded,
                color: const Color(0xFF00E676),
                isSelected: form.direction == SignalDirection.buy,
                onTap: () => notifier.updateDirection(SignalDirection.buy),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DirectionButton(
                label: 'VENTA',
                icon: Icons.arrow_downward_rounded,
                color: const Color(0xFFFF5252),
                isSelected: form.direction == SignalDirection.sell,
                onTap: () => notifier.updateDirection(SignalDirection.sell),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SegmentedSelector<String>(
          label: 'Timeframe',
          options: _timeframes
              .map((tf) => _Option(value: tf, label: tf.toUpperCase()))
              .toList(),
          selected: form.timeframe,
          onSelect: notifier.updateTimeframe,
        ),
      ],
    );
  }
}

class _DirectionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _DirectionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.08),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: isSelected ? color : Colors.white38, size: 22),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                  color: isSelected ? color : Colors.white38,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: 1,
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Sección: Precios (entrada y SL) ─────────────────────────────────────────

class _PriceLevelsSection extends ConsumerWidget {
  const _PriceLevelsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(adminSignalFormProvider.notifier);

    return Row(
      children: [
        Expanded(
          child: _PriceField(
            label: 'Precio de entrada',
            color: Colors.white,
            onChanged: (v) => notifier.updateEntryPrice(v),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PriceField(
            label: 'Stop Loss',
            color: const Color(0xFFFF5252),
            onChanged: (v) => notifier.updateStopLoss(v),
          ),
        ),
      ],
    );
  }
}

// ─── Sección: Take Profits ────────────────────────────────────────────────────

class _TakeProfitsSection extends ConsumerWidget {
  const _TakeProfitsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(adminSignalFormProvider);
    final notifier = ref.read(adminSignalFormProvider.notifier);

    return Column(
      children: form.takeProfits.map((tp) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              // Label
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF00E676).withValues(alpha: 0.3),
                  ),
                ),
                child: Center(
                  child: Text('TP${tp.index}',
                      style: const TextStyle(
                          color: Color(0xFF00E676),
                          fontSize: 10,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 10),
              // Precio
              Expanded(
                flex: 2,
                child: _PriceField(
                  label: 'Precio',
                  color: const Color(0xFF00E676),
                  onChanged: (v) =>
                      notifier.updateTp(tp.index, price: v),
                ),
              ),
              const SizedBox(width: 8),
              // % ganancia (opcional, lo puede calcular el admin)
              Expanded(
                child: _PriceField(
                  label: '% ganancia',
                  color: Colors.white54,
                  suffix: '%',
                  onChanged: (v) =>
                      notifier.updateTp(tp.index, percentage: v),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ─── VIP Toggle ───────────────────────────────────────────────────────────────

class _VipSection extends ConsumerWidget {
  const _VipSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(adminSignalFormProvider);
    final notifier = ref.read(adminSignalFormProvider.notifier);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Señal VIP',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14)),
              const SizedBox(height: 2),
              Text('Solo usuarios VIP verán los precios',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4), fontSize: 12)),
            ],
          ),
        ),
        Switch.adaptive(
          value: form.isVip,
          onChanged: notifier.updateIsVip,
          activeTrackColor: const Color(0xFFFFD700),
        ),
      ],
    );
  }
}

// ─── Análisis ─────────────────────────────────────────────────────────────────

class _AnalysisSection extends ConsumerWidget {
  const _AnalysisSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(adminSignalFormProvider.notifier);

    return _AdminTextField(
      label: 'Análisis técnico',
      hint: 'Descripción del setup, confluencias, zona de soporte...',
      minLines: 4,
      maxLines: 8,
      onChanged: notifier.updateAnalysis,
    );
  }
}

// ─── Errores de validación ────────────────────────────────────────────────────

class _ValidationErrors extends ConsumerWidget {
  const _ValidationErrors();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(adminSignalFormProvider);
    final errors = form.validationErrors;

    if (errors.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFF5252).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF5252).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFFF5252), size: 16),
              SizedBox(width: 6),
              Text('Corrige estos campos',
                  style: TextStyle(
                      color: Color(0xFFFF5252),
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          ...errors.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $e',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Submit Bar ───────────────────────────────────────────────────────────────

class _SubmitBar extends ConsumerWidget {
  final AsyncValue<String?> submitState;
  const _SubmitBar({required this.submitState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(adminSignalFormProvider);
    final isLoading = submitState.isLoading;
    final isValid = form.isValid;

    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.07))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: ElevatedButton(
            onPressed: isLoading || !isValid
                ? null
                : () => ref
                    .read(adminCreateSignalProvider.notifier)
                    .submit(form),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isValid ? const Color(0xFF6C63FF) : Colors.white12,
              disabledBackgroundColor:
                  isValid ? const Color(0xFF6C63FF).withValues(alpha: 0.5) : Colors.white12,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : Text(
                    isValid ? 'Publicar señal' : 'Completa el formulario',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15),
                  ),
          ),
        ),
      ),
    );
  }
}

// ─── Widgets reutilizables ────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _AdminTextField extends StatelessWidget {
  final String label;
  final String hint;
  final String? initialValue;
  final void Function(String) onChanged;
  final int minLines;
  final int maxLines;
  final TextCapitalization textCapitalization;

  const _AdminTextField({
    required this.label,
    required this.hint,
    this.initialValue,
    required this.onChanged,
    this.minLines = 1,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      minLines: minLines,
      maxLines: maxLines,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 13),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF6C63FF)),
        ),
      ),
    );
  }
}

class _PriceField extends StatelessWidget {
  final String label;
  final Color color;
  final String? suffix;
  final void Function(double) onChanged;

  const _PriceField({
    required this.label,
    required this.color,
    required this.onChanged,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
      style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11),
        suffixText: suffix,
        suffixStyle: TextStyle(color: Colors.white38, fontSize: 12),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.04),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color.withValues(alpha: 0.5)),
        ),
      ),
    );
  }
}

class _Option<T> {
  final T value;
  final String label;
  const _Option({required this.value, required this.label});
}

class _SegmentedSelector<T> extends StatelessWidget {
  final String label;
  final List<_Option<T>> options;
  final T selected;
  final void Function(T) onSelect;

  const _SegmentedSelector({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: options.map((opt) {
              final isSelected = opt.value == selected;
              return GestureDetector(
                onTap: () => onSelect(opt.value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF6C63FF).withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(opt.label,
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFF6C63FF)
                            : Colors.white38,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      )),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
