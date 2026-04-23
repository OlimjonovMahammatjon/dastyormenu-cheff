import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock_data/models/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../kitchen_display/providers/orders_provider.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(ordersProvider);
    final filtered = (_filter == null
            ? all
            : all.where((o) => o.status == _filter).toList())
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      backgroundColor: AppTheme.headerBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Container(
              color: AppTheme.cardBackground,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded,
                      color: AppTheme.cooking, size: 22),
                  const SizedBox(width: 10),
                  const Text(
                    'Buyurtmalar',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.cooking.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Jami: ${all.length}',
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.cooking,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            // ── Filter chips ─────────────────────────────────────────────────
            Container(
              color: AppTheme.columnBackground,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _Chip(
                        label: 'Barchasi',
                        selected: _filter == null,
                        color: Colors.white70,
                        onTap: () => setState(() => _filter = null)),
                    const SizedBox(width: 8),
                    _Chip(
                        label: 'Yangi',
                        selected: _filter == OrderStatus.pending,
                        color: AppTheme.pending,
                        onTap: () =>
                            setState(() => _filter = OrderStatus.pending)),
                    const SizedBox(width: 8),
                    _Chip(
                        label: 'Tayyorlanmoqda',
                        selected: _filter == OrderStatus.cooking,
                        color: AppTheme.cooking,
                        onTap: () =>
                            setState(() => _filter = OrderStatus.cooking)),
                    const SizedBox(width: 8),
                    _Chip(
                        label: 'Tayyor',
                        selected: _filter == OrderStatus.ready,
                        color: AppTheme.ready,
                        onTap: () =>
                            setState(() => _filter = OrderStatus.ready)),
                  ],
                ),
              ),
            ),

            // ── List ─────────────────────────────────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text('Buyurtmalar yo\'q',
                          style: TextStyle(
                              color: Color(0xFF6B6B8A), fontSize: 15)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(14),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) =>
                          _OrderTile(order: filtered[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Filter chip ───────────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _Chip(
      {required this.label,
      required this.selected,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected
                  ? color
                  : Colors.white.withValues(alpha: 0.1),
              width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight:
                selected ? FontWeight.w600 : FontWeight.normal,
            color: selected ? color : const Color(0xFF6B6B8A),
          ),
        ),
      ),
    );
  }
}

// ── Order tile ────────────────────────────────────────────────────────────────
class _OrderTile extends StatelessWidget {
  final Order order;
  const _OrderTile({required this.order});

  Color get _color {
    switch (order.status) {
      case OrderStatus.pending:
        return AppTheme.pending;
      case OrderStatus.cooking:
        return AppTheme.cooking;
      case OrderStatus.ready:
        return AppTheme.ready;
    }
  }

  String get _statusLabel {
    switch (order.status) {
      case OrderStatus.pending:
        return 'Yangi';
      case OrderStatus.cooking:
        return 'Tayyorlanmoqda';
      case OrderStatus.ready:
        return 'Tayyor';
    }
  }

  String get _timeAgo {
    final m = DateTime.now().difference(order.createdAt).inMinutes;
    if (m < 1) return 'Hozirgina';
    if (m < 60) return '$m daqiqa oldin';
    return '${m ~/ 60}s ${m % 60}d oldin';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withValues(alpha: 0.25)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding:
              const EdgeInsets.fromLTRB(14, 0, 14, 12),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '${order.tableNumber}',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _color),
              ),
            ),
          ),
          title: Text(
            '${order.tableNumber}-stol',
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white),
          ),
          subtitle: Text(
            '${order.items.length} mahsulot  •  $_timeAgo',
            style: const TextStyle(
                fontSize: 11, color: Color(0xFF6B6B8A)),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _statusLabel,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _color),
            ),
          ),
          children: order.items
              .map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Text(item.menuItem.imageAsset,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.quantity}x ${item.menuItem.name}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xDEFFFFFF)),
                              ),
                              if (item.specialInstructions != null)
                                Text(
                                  '⚠ ${item.specialInstructions}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.cooking,
                                      fontStyle: FontStyle.italic),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '${item.menuItem.prepTime} min',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6B6B8A)),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }
}
