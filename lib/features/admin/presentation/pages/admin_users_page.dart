// lib/features/admin/presentation/pages/admin_users_page.dart
//
// Gestión de usuarios: lista, búsqueda, cambio de tier VIP/Free.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/admin_entities.dart';
import '../providers/admin_providers.dart';

final _dateFormatter = DateFormat('dd MMM yyyy');

class AdminUsersPage extends ConsumerStatefulWidget {
  const AdminUsersPage({super.key});

  @override
  ConsumerState<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends ConsumerState<AdminUsersPage> {
  String? _tierFilter;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(
      adminUsersProvider(tier: _tierFilter, search: _searchQuery.isEmpty ? null : _searchQuery),
    );

    // Feedback de actualización de tier
    ref.listen(adminUpdateUserTierProvider, (prev, next) {
      if (next is AsyncData && prev is! AsyncData) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tier actualizado correctamente'),
            backgroundColor: Color(0xFF00E676),
            duration: Duration(seconds: 2),
          ),
        );
      } else if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${(next as AsyncError).error}'),
            backgroundColor: const Color(0xFFFF5252),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        title: const Text('Usuarios',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white70, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // ── Búsqueda ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
               controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar por email o nombre...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                prefixIcon: Icon(Icons.search,
                    color: Colors.white.withValues(alpha: 0.3), size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            color: Colors.white38, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // ── Filter tabs: All / VIP / Free ─────────────────
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _TierTab(
                  label: 'Todos',
                  isSelected: _tierFilter == null,
                  onTap: () => setState(() => _tierFilter = null),
                ),
                const SizedBox(width: 8),
                _TierTab(
                  label: '👑 VIP',
                  isSelected: _tierFilter == 'vip',
                  color: const Color(0xFFFFD700),
                  onTap: () => setState(() => _tierFilter = 'vip'),
                ),
                const SizedBox(width: 8),
                _TierTab(
                  label: 'Free',
                  isSelected: _tierFilter == 'free',
                  color: Colors.white38,
                  onTap: () => setState(() => _tierFilter = 'free'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: Colors.white.withValues(alpha: 0.07)),

          // ── Lista ──────────────────────────────────────────
          Expanded(
            child: usersAsync.when(
              data: (users) => users.isEmpty
                  ? _EmptyState(search: _searchQuery)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      itemCount: users.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _UserTile(user: users[i]),
                    ),
              loading: () => const Center(
                child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
              ),
              error: (e, _) => Center(
                child: Text('Error: $e',
                    style: const TextStyle(color: Colors.white70)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── User Tile ────────────────────────────────────────────────────────────────

class _UserTile extends ConsumerWidget {
  final AdminUserSummary user;
  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVip = user.isVip;
    final tierNotifier = ref.read(adminUpdateUserTierProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF131722),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
           color: isVip
              ? const Color(0xFFFFD700).withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isVip
                  ? const Color(0xFFFFD700).withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user.displayNameOrEmail.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: isVip ? const Color(0xFFFFD700) : Colors.white54,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.displayNameOrEmail,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (user.isAdmin) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                           color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                             color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Text('ADMIN',
                            style: TextStyle(
                                color: Color(0xFF6C63FF),
                                fontSize: 8,
                                fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.35), fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
                if (isVip && user.subscriptionExpiresAt != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'VIP hasta ${_dateFormatter.format(user.subscriptionExpiresAt!)}',
                    style: TextStyle(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                        fontSize: 10),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Toggle VIP/Free
          if (!user.isAdmin)
            GestureDetector(
              onTap: () => _showTierDialog(context, ref, tierNotifier),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  gradient: isVip
                      ? const LinearGradient(colors: [
                          Color(0xFFFFD700),
                          Color(0xFFFFA000)
                        ])
                      : null,
                  color: isVip ? null : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(8),
                  border: isVip
                      ? null
                      : Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Text(
                  isVip ? '👑 VIP' : 'Free',
                  style: TextStyle(
                    color: isVip ? Colors.black : Colors.white38,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showTierDialog(
    BuildContext context,
    WidgetRef ref,
    AdminUpdateUserTierNotifier notifier,
  ) {
    final isVip = user.isVip;
    DateTime? selectedExpiry =
        user.subscriptionExpiresAt ?? DateTime.now().add(const Duration(days: 30));

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131722),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isVip
                    ? 'Revocar VIP — ${user.displayNameOrEmail}'
                    : 'Dar VIP — ${user.displayNameOrEmail}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700),
              ),

              if (!isVip) ...[
                const SizedBox(height: 16),
                Text('Expiración',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4), fontSize: 12)),
                const SizedBox(height: 8),
                // Selector de duración rápida
                Wrap(
                  spacing: 8,
                  children: [
                    _DurationChip(
                      label: '30 días',
                      onTap: () => setModalState(() => selectedExpiry =
                          DateTime.now().add(const Duration(days: 30))),
                    ),
                    _DurationChip(
                      label: '90 días',
                      onTap: () => setModalState(() => selectedExpiry =
                          DateTime.now().add(const Duration(days: 90))),
                    ),
                    _DurationChip(
                      label: '1 año',
                      onTap: () => setModalState(() => selectedExpiry =
                          DateTime.now().add(const Duration(days: 365))),
                    ),
                    _DurationChip(
                      label: 'Sin límite',
                      onTap: () => setModalState(() => selectedExpiry = null),
                    ),
                  ],
                ),
                if (selectedExpiry != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Expira: ${_dateFormatter.format(selectedExpiry!)}',
                    style: TextStyle(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.7),
                        fontSize: 12),
                  ),
                ],
              ],

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isVip
                        ? const Color(0xFFFF5252)
                        : const Color(0xFFFFD700),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    notifier.updateTier(
                      user.uid,
                      isVip ? 'free' : 'vip',
                      expiresAt: isVip ? null : selectedExpiry,
                    );
                  },
                  child: Text(
                    isVip ? 'Revocar VIP' : 'Dar VIP',
                    style: TextStyle(
                      color: isVip ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _TierTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _TierTab({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.08),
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

class _DurationChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _DurationChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String search;
  const _EmptyState({required this.search});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('👤', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 20),
          Text(
             search.isNotEmpty
                ? 'Sin resultados para "$search"'
                : 'Sin usuarios registrados',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
