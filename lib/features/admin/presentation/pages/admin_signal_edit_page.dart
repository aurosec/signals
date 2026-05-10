// lib/features/admin/presentation/pages/admin_signal_edit_page.dart
//
// Edición total de señal activa. El formulario más complejo del admin.
// Cada sección dispara un evento específico en el EventStore.
// Incluye toggle de notificación push por operación.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../signals/domain/entities/signal_entity.dart';
import '../../../signals/presentation/providers/signals_providers.dart';
import '../../domain/entities/admin_entities.dart';
import '../providers/admin_providers.dart';

final _priceFormatter = NumberFormat('#,##0.#####', 'en_US');

class AdminSignalEditPage extends ConsumerWidget {
  final String signalId;
  const AdminSignalEditPage({super.key, required this.signalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signalAsync = ref.watch(signalDetailStreamProvider(signalId));

    // Mostrar resultado de la operación
    ref.listen(adminSignalOperationProvider, (_, next) {
      next.whenOrNull(
        data: (_) => _showSuccess(context),
        error: (e, _) => _showError(context, e.toString()),
      );
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: _buildAppBar(context, signalAsync),
      body: signalAsync.when(
        data: (result) => result.fold(
          (f) => Center(child: Text(f.toString(),
              style: const TextStyle(color: Colors.white70))),
          (signal) => _EditBody(signal: signal, signalId: signalId),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
        ),
        error: (e, _) => Center(child: Text('Error: $e',
            style: const TextStyle(color: Color(0xFFFF5252)))),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, AsyncValue signalAsync) {
    final pair = signalAsync.value?.fold((_) => '...', (s) => s.pair) ?? '...';
    return AppBar(
      backgroundColor: const Color(0xFF0D1117),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded,
            color: Colors.white70, size: 20),
        onPressed: () => context.pop(),
      ),
      title: Text('Editar — $pair',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      actions: [
        // Ver historial de eventos
        IconButton(
          icon: const Icon(Icons.history_rounded,
              color: Colors.white38, size: 22),
          tooltip: 'Historial de eventos',
          onPressed: () =>
              context.push('${context.namedLocation('admin_signal_edit', pathParameters: {'id': signalId})}/events'),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  void _showSuccess(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(children: [
          Icon(Icons.check_circle, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Text('Operación ejecutada', style: TextStyle(color: Colors.white)),
        ]),
        backgroundColor: Color(0xFF00E676),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFFF5252),
      ),
    );
  }
}

// ─── Cuerpo principal ─────────────────────────────────────────────────────────

class _EditBody extends ConsumerWidget {
  final SignalEntity signal;
  final String signalId;

  const _EditBody({required this.signal, required this.signalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // ── Resumen de la señal ──────────────────────────────
        _SignalSummaryCard(signal: signal),
        const SizedBox(height: 16),

        // ── Acciones de ciclo de vida ────────────────────────
        if (!signal.isClosed) ...[
          _LifecycleActionsSection(signal: signal, signalId: signalId),
          const SizedBox(height: 16),
        ],

        // ── Editar Stop Loss ─────────────────────────────────
        if (signal.isActive || signal.status == SignalStatus.pending) ...[
          _EditSlSection(signal: signal, signalId: signalId),
          const SizedBox(height: 16),

          // ── Editar Take Profits ──────────────────────────────
          _EditTpsSection(signal: signal, signalId: signalId),
          const SizedBox(height: 16),

          // ── Cierre parcial ───────────────────────────────────
          _PartialCloseSection(signal: signal, signalId: signalId),
          const SizedBox(height: 16),
        ],

        // ── Historial de eventos ─────────────────────────────
        _EventHistorySection(signalId: signalId),
      ],
    );
  }
}

// ─── Summary Card ─────────────────────────────────────────────────────────────

class _SignalSummaryCard extends StatelessWidget {
  final SignalEntity signal;
  const _SignalSummaryCard({required this.signal});

  @override
  Widget build(BuildContext context) {
    final isBuy = signal.direction == SignalDirection.buy;
    final dirColor = isBuy ? const Color(0xFF00E676) : const Color(0xFFFF5252);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(signal.pair,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
              const SizedBox(width: 10),
              _DirectionPill(isBuy: isBuy, color: dirColor),
              const Spacer(),
              _StatusChip(status: signal.status),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _InfoCell(label: 'ENTRADA', value: _priceFormatter.format(signal.entryPrice)),
              const SizedBox(width: 20),
              _InfoCell(
                label: 'STOP LOSS',
                value: _priceFormatter.format(signal.stopLoss),
                color: const Color(0xFFFF5252),
              ),
              const Spacer(),
              _InfoCell(
                label: 'R:R',
                value: '1:${signal.riskRewardRatio.toStringAsFixed(1)}',
                color: signal.riskRewardRatio >= 2
                    ? const Color(0xFF00E676)
                    : Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Acciones de ciclo de vida ────────────────────────────────────────────────

class _LifecycleActionsSection extends ConsumerWidget {
  final SignalEntity signal;
  final String signalId;
  const _LifecycleActionsSection({required this.signal, required this.signalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(adminSignalOperationProvider.notifier);

    return _Section(
      title: 'ESTADO',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (signal.status == SignalStatus.pending)
            _ActionButton(
              label: 'Activar',
              icon: Icons.play_arrow_rounded,
              color: const Color(0xFF00E676),
              onTap: () => notifier.activateSignal(signalId, expectedVersion: signal.version),
            ),
          _ActionButton(
            label: 'Cerrar',
            icon: Icons.stop_circle_outlined,
            color: Colors.orange,
            onTap: () => _showCloseDialog(context, ref),
          ),
          _ActionButton(
            label: 'Cancelar',
            icon: Icons.cancel_outlined,
            color: const Color(0xFFFF5252),
            onTap: () => _showCancelConfirm(context, ref),
          ),
        ],
      ),
    );
  }

  void _showCloseDialog(BuildContext context, WidgetRef ref) {
    final priceController = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131722),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cerrar señal',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _InputField(
              controller: priceController,
              label: 'Precio de cierre',
              hint: _priceFormatter.format(signal.currentPrice ?? signal.entryPrice),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  final price = double.tryParse(priceController.text) ?? 0;
                  if (price <= 0) return;
                  Navigator.pop(context);
                  ref.read(adminSignalOperationProvider.notifier)
                      .closeSignal(
                        signalId,
                        expectedVersion: signal.version,
                        reason: 'manual',
                        closedAtPrice: price,
                      );
                },
                child: const Text('Confirmar cierre',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelConfirm(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF131722),
        title: const Text('¿Cancelar señal?',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Se enviará una notificación a todos los suscriptores de ${signal.pair}.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5252)),
            onPressed: () {
              Navigator.pop(context);
              ref
                  .read(adminSignalOperationProvider.notifier)
                  .cancelSignal(signalId, expectedVersion: signal.version);
            },
            child: const Text('Sí, cancelar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─── Editar SL ────────────────────────────────────────────────────────────────

class _EditSlSection extends ConsumerStatefulWidget {
  final SignalEntity signal;
  final String signalId;
  const _EditSlSection({required this.signal, required this.signalId});

  @override
  ConsumerState<_EditSlSection> createState() => _EditSlSectionState();
}

class _EditSlSectionState extends ConsumerState<_EditSlSection> {
  final _slController = TextEditingController();
  bool _sendNotification = true;

  @override
  void dispose() {
    _slController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(adminSignalOperationProvider.notifier);

    return _Section(
      title: 'STOP LOSS',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Valor actual
          Text(
            'Actual: ${_priceFormatter.format(widget.signal.stopLoss)}',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4), fontSize: 12),
          ),
          const SizedBox(height: 12),

          // Botón rápido — Mover a BE
          _NotifActionButton(
            label: 'Mover SL a Break Even',
            subtitle: 'SL = ${_priceFormatter.format(widget.signal.entryPrice)} (entrada)',
            icon: Icons.shield_outlined,
            color: const Color(0xFF00E676),
            sendNotification: _sendNotification,
            onNotifChanged: (v) => setState(() => _sendNotification = v),
            onTap: () => notifier.moveSLToBreakEven(
              widget.signalId,
              expectedVersion: widget.signal.version,
              sendNotification: _sendNotification,
            ),
          ),

          const SizedBox(height: 12),
          const Divider(color: Colors.white12),
          const SizedBox(height: 12),

          // Campo manual — nuevo SL
          Row(
            children: [
              Expanded(
                child: _InputField(
                  controller: _slController,
                  label: 'Nuevo SL',
                  hint: _priceFormatter.format(widget.signal.stopLoss),
                ),
              ),
              const SizedBox(width: 10),
              _NotifToggle(
                value: _sendNotification,
                onChanged: (v) => setState(() => _sendNotification = v),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: _SubmitButton(
              label: 'Actualizar SL',
              onTap: () {
                final newSl = double.tryParse(_slController.text);
                if (newSl == null || newSl <= 0) return;
                notifier.updateStopLoss(
                  widget.signalId,
                  expectedVersion: widget.signal.version,
                  newSl: newSl,
                  sendNotification: _sendNotification,
                  reason: 'rolling_sl',
                );
                _slController.clear();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Editar TPs ───────────────────────────────────────────────────────────────

class _EditTpsSection extends ConsumerStatefulWidget {
  final SignalEntity signal;
  final String signalId;
  const _EditTpsSection({required this.signal, required this.signalId});

  @override
  ConsumerState<_EditTpsSection> createState() => _EditTpsSectionState();
}

class _EditTpsSectionState extends ConsumerState<_EditTpsSection> {
  bool _sendNotification = true;

  @override
  Widget build(BuildContext context) {


    return _Section(
      title: 'TAKE PROFITS',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TPs existentes
          ...widget.signal.takeProfits.map((tp) => _TpEditRow(
                tp: tp,
                signalId: widget.signalId,
                signalVersion: widget.signal.version,
                sendNotification: _sendNotification,
                onNotifChanged: (v) => setState(() => _sendNotification = v),
              )),

          const SizedBox(height: 12),
          const Divider(color: Colors.white12),
          const SizedBox(height: 12),

          // Agregar TP nuevo
          _AddTpRow(
            signalId: widget.signalId,
            signalVersion: widget.signal.version,
            sendNotification: _sendNotification,
            onNotifChanged: (v) => setState(() => _sendNotification = v),
          ),
        ],
      ),
    );
  }
}

class _TpEditRow extends ConsumerStatefulWidget {
  final TakeProfitLevel tp;
  final String signalId;
  final int signalVersion;
  final bool sendNotification;
  final ValueChanged<bool> onNotifChanged;

  const _TpEditRow({
    required this.tp,
    required this.signalId,
    required this.signalVersion,
    required this.sendNotification,
    required this.onNotifChanged,
  });

  @override
  ConsumerState<_TpEditRow> createState() => _TpEditRowState();
}

class _TpEditRowState extends ConsumerState<_TpEditRow> {
  final _priceCtrl = TextEditingController();
  final _pctCtrl = TextEditingController();

  @override
  void dispose() {
    _priceCtrl.dispose();
    _pctCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tp = widget.tp;
    final hitColor = const Color(0xFF00E676);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Badge TP
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: tp.isHit
                      ? hitColor.withValues(alpha: 0.15)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: tp.isHit
                        ? hitColor.withValues(alpha: 0.4)
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (tp.isHit)
                    const Icon(Icons.check, color: Color(0xFF00E676), size: 12),
                  Text('TP${tp.index}',
                      style: TextStyle(
                          color: tp.isHit ? hitColor : Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ]),
              ),
              const SizedBox(width: 8),
              Text(_priceFormatter.format(tp.price),
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Text('+${tp.percentage.toStringAsFixed(2)}%',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.35), fontSize: 12)),
            ],
          ),
          if (!tp.isHit) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _InputField(
                    controller: _priceCtrl,
                    label: 'Nuevo precio',
                    hint: _priceFormatter.format(tp.price),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _InputField(
                    controller: _pctCtrl,
                    label: '% ganancia',
                    hint: tp.percentage.toStringAsFixed(2),
                    suffix: '%',
                  ),
                ),
                const SizedBox(width: 8),
                _NotifToggle(
                  value: widget.sendNotification,
                  onChanged: widget.onNotifChanged,
                ),
              ],
            ),
            const SizedBox(height: 6),
            _SubmitButton(
              label: 'Actualizar TP${tp.index}',
              onTap: () {
                final price = double.tryParse(_priceCtrl.text);
                final pct = double.tryParse(_pctCtrl.text);
                if (price == null || price <= 0) return;
                ref
                    .read(adminSignalOperationProvider.notifier)
                    .updateTpPrice(
                      widget.signalId,
                      expectedVersion: widget.signalVersion,
                      tpIndex: tp.index,
                      newPrice: price,
                      newPercentage: pct ?? tp.percentage,
                      sendNotification: widget.sendNotification,
                    );
                _priceCtrl.clear();
                _pctCtrl.clear();
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _AddTpRow extends ConsumerStatefulWidget {
  final String signalId;
  final int signalVersion;
  final bool sendNotification;
  final ValueChanged<bool> onNotifChanged;

  const _AddTpRow({
    required this.signalId,
    required this.signalVersion,
    required this.sendNotification,
    required this.onNotifChanged,
  });

  @override
  ConsumerState<_AddTpRow> createState() => _AddTpRowState();
}

class _AddTpRowState extends ConsumerState<_AddTpRow> {
  final _priceCtrl = TextEditingController();
  final _pctCtrl = TextEditingController();

  @override
  void dispose() {
    _priceCtrl.dispose();
    _pctCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Añadir TP nuevo',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _InputField(
                  controller: _priceCtrl, label: 'Precio', hint: '0.00'),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _InputField(
                  controller: _pctCtrl,
                  label: '% ganancia',
                  hint: '0.00',
                  suffix: '%'),
            ),
            const SizedBox(width: 8),
            _NotifToggle(
              value: widget.sendNotification,
              onChanged: widget.onNotifChanged,
            ),
          ],
        ),
        const SizedBox(height: 8),
        _SubmitButton(
          label: 'Agregar TP',
          icon: Icons.add,
          onTap: () {
            final price = double.tryParse(_priceCtrl.text);
            final pct = double.tryParse(_pctCtrl.text) ?? 0;
            if (price == null || price <= 0) return;
            ref
                .read(adminSignalOperationProvider.notifier)
                .addTakeProfit(
                  widget.signalId,
                  expectedVersion: widget.signalVersion,
                  price: price,
                  percentage: pct,
                  sendNotification: widget.sendNotification,
                );
            _priceCtrl.clear();
            _pctCtrl.clear();
          },
        ),
      ],
    );
  }
}

// ─── Cierre Parcial ───────────────────────────────────────────────────────────

class _PartialCloseSection extends ConsumerStatefulWidget {
  final SignalEntity signal;
  final String signalId;
  const _PartialCloseSection({required this.signal, required this.signalId});

  @override
  ConsumerState<_PartialCloseSection> createState() =>
      _PartialCloseSectionState();
}

class _PartialCloseSectionState extends ConsumerState<_PartialCloseSection> {
  double _selectedPct = 50;
  final _priceCtrl = TextEditingController();
  bool _sendNotification = true;

  static const _options = [25.0, 50.0, 75.0];

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'CIERRE PARCIAL',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selector de %
          Row(
            children: _options.map((pct) {
              final isSelected = _selectedPct == pct;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedPct = pct),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: EdgeInsets.only(right: pct != 75 ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF6C63FF).withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Center(
                      child: Text('${pct.toInt()}%',
                          style: TextStyle(
                            color: isSelected
                                ? const Color(0xFF6C63FF)
                                : Colors.white38,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                            fontSize: 14,
                          )),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _InputField(
                  controller: _priceCtrl,
                  label: 'Precio de cierre',
                  hint: _priceFormatter.format(
                      widget.signal.currentPrice ?? widget.signal.entryPrice),
                ),
              ),
              const SizedBox(width: 10),
              _NotifToggle(
                value: _sendNotification,
                onChanged: (v) => setState(() => _sendNotification = v),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: _SubmitButton(
              label: 'Ejecutar cierre ${_selectedPct.toInt()}%',
              icon: Icons.call_split_rounded,
              onTap: () {
                final price = double.tryParse(_priceCtrl.text);
                if (price == null || price <= 0) return;

                final entry = widget.signal.entryPrice;
                final profitPct = widget.signal.direction == SignalDirection.buy
                    ? ((price - entry) / entry * 100)
                    : ((entry - price) / entry * 100);

                ref
                    .read(adminSignalOperationProvider.notifier)
                    .partialClose(
                      widget.signalId,
                      expectedVersion: widget.signal.version,
                      percentage: _selectedPct,
                      closePrice: price,
                      profitPercent: profitPct,
                      sendNotification: _sendNotification,
                    );
                _priceCtrl.clear();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Historial de eventos (mini) ──────────────────────────────────────────────

class _EventHistorySection extends ConsumerWidget {
  final String signalId;
  const _EventHistorySection({required this.signalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(signalEventHistoryProvider(signalId));

    return _Section(
      title: 'ÚLTIMOS EVENTOS',
      child: eventsAsync.when(
        data: (events) {
          if (events.isEmpty) {
            return Text('Sin eventos',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.3)));
          }
          return Column(
            children: events.take(5).map((e) => _EventTile(event: e)).toList(),
          );
        },
        loading: () => const SizedBox(
          height: 40,
          child: Center(
            child: CircularProgressIndicator(
                strokeWidth: 1.5, color: Color(0xFF6C63FF)),
          ),
        ),
        error: (e, _) => Text('Error: $e',
            style: const TextStyle(color: Color(0xFFFF5252), fontSize: 12)),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final AdminSignalEvent event;
  const _EventTile({required this.event});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF6C63FF),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(event.type,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ),
          Text(
            DateFormat('dd/MM HH:mm').format(event.createdAt),
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.3), fontSize: 11),
          ),
        ],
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
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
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

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final String? suffix;

  const _InputField({
    required this.controller,
    required this.label,
    required this.hint,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11),
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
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
          borderSide: const BorderSide(color: Color(0xFF6C63FF)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

class _NotifToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _NotifToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(value ? Icons.notifications_active : Icons.notifications_off,
            color: value ? const Color(0xFF6C63FF) : Colors.white24,
            size: 18),
        const SizedBox(height: 2),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: const Color(0xFF6C63FF),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

class _NotifActionButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool sendNotification;
  final ValueChanged<bool> onNotifChanged;
  final VoidCallback onTap;

  const _NotifActionButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.sendNotification,
    required this.onNotifChanged,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                  Text(subtitle,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4), fontSize: 11)),
                ],
              ),
            ),
            // Toggle de notificación inline
            GestureDetector(
              onTap: () => onNotifChanged(!sendNotification),
              child: Icon(
                sendNotification
                    ? Icons.notifications_active
                    : Icons.notifications_off,
                color: sendNotification ? const Color(0xFF6C63FF) : Colors.white24,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _SubmitButton({required this.label, this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: const Color(0xFF6C63FF).withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: const Color(0xFF6C63FF), size: 16),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: const TextStyle(
                    color: Color(0xFF6C63FF),
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

BoxDecoration _cardDeco() => BoxDecoration(
      color: const Color(0xFF131722),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
    );

class _DirectionPill extends StatelessWidget {
  final bool isBuy;
  final Color color;
  const _DirectionPill({required this.isBuy, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(isBuy ? 'LONG' : 'SHORT',
          style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8)),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final SignalStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      SignalStatus.active => ('ACTIVA', const Color(0xFF00E676)),
      SignalStatus.pending => ('PENDIENTE', Colors.orange),
      SignalStatus.tp1Hit ||
      SignalStatus.tp2Hit ||
      SignalStatus.tp3Hit => ('EN CURSO', const Color(0xFF00E676)),
      SignalStatus.fullTarget ||
      SignalStatus.closedProfit => ('✓ WIN', const Color(0xFF00E676)),
      SignalStatus.closedLoss => ('SL HIT', const Color(0xFFFF5252)),
      _ => (status.name.toUpperCase(), Colors.grey),
    };

    return Text(label,
        style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700));
  }
}

class _InfoCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _InfoCell({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35),
                fontSize: 9,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 3),
        Text(value,
            style: TextStyle(
                color: color ?? Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}
