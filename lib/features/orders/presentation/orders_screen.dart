import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock_data/models/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../kitchen_display/providers/orders_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Filter definition
// ─────────────────────────────────────────────────────────────────────────────
class _FilterDef {
  final String label;
  final OrderStatus? status; // null = barchasi
  final Color color;
  final IconData icon;
  const _FilterDef(this.label, this.status, this.color, this.icon);
}

const _filters = [
  _FilterDef('Barchasi',       null,                   Color(0xFFB0B0C8), Icons.list_rounded),
  _FilterDef('Yangi',          OrderStatus.pending,    AppTheme.pending,  Icons.fiber_new_rounded),
  _FilterDef('Tayyorlanmoqda', OrderStatus.cooking,    AppTheme.cooking,  Icons.local_fire_department_rounded),
  _FilterDef('Tayyor',         OrderStatus.ready,      AppTheme.ready,    Icons.check_circle_rounded),
  _FilterDef('Olib ketilgan',  OrderStatus.delivered,  Color(0xFF9E9E9E), Icons.delivery_dining_rounded),
];

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  int _filterIndex = 0;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(ordersProvider);
    final selectedStatus = _filters[_filterIndex].status;

    final filtered = (selectedStatus == null
            ? all
            : all.where((o) => o.status == selectedStatus).toList())
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Count per filter
    final counts = _filters.map((f) {
      if (f.status == null) return all.length;
      return all.where((o) => o.status == f.status).length;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.headerBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Container(
              color: AppTheme.cardBackground,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded,
                      color: AppTheme.cooking, size: 22),
                  const SizedBox(width: 10),
                  const Text('Buyurtmalar',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(_filters.length, (i) {
                    final f = _filters[i];
                    final selected = _filterIndex == i;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _filterIndex = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? f.color.withValues(alpha: 0.18)
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? f.color
                                  : Colors.white.withValues(alpha: 0.08),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(f.icon,
                                  size: 14,
                                  color: selected
                                      ? f.color
                                      : const Color(0xFF6B6B8A)),
                              const SizedBox(width: 5),
                              Text(
                                f.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                  color: selected
                                      ? f.color
                                      : const Color(0xFF6B6B8A),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: f.color.withValues(
                                      alpha: selected ? 0.25 : 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${counts[i]}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: f.color),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

            // ── List ─────────────────────────────────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inbox_rounded,
                              size: 52,
                              color: _filters[_filterIndex]
                                  .color
                                  .withValues(alpha: 0.2)),
                          const SizedBox(height: 12),
                          Text(
                            'Buyurtmalar yo\'q',
                            style: TextStyle(
                                color: _filters[_filterIndex]
                                    .color
                                    .withValues(alpha: 0.4),
                                fontSize: 15),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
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

// ─────────────────────────────────────────────────────────────────────────────
// Order tile
// ─────────────────────────────────────────────────────────────────────────────
class _OrderTile extends ConsumerWidget {
  final Order order;
  const _OrderTile({required this.order});

  Color get _color {
    switch (order.status) {
      case OrderStatus.pending:   return AppTheme.pending;
      case OrderStatus.cooking:   return AppTheme.cooking;
      case OrderStatus.ready:     return AppTheme.ready;
      case OrderStatus.delivered: return const Color(0xFF9E9E9E);
    }
  }

  String get _timeAgo {
    final m = DateTime.now().difference(order.createdAt).inMinutes;
    if (m < 1) return 'Hozirgina';
    if (m < 60) return '$m daqiqa oldin';
    return '${m ~/ 60}s ${m % 60}d oldin';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDelivered = order.status == OrderStatus.delivered;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // ── Tile header ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Table badge
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _color.withValues(alpha: 0.3)),
                  ),
                  child: Center(
                    child: Text(
                      '${order.tableNumber}',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _color),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.tableNumber}-stol',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${order.items.length} mahsulot  •  $_timeAgo',
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF6B6B8A)),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _color.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isDelivered)
                        const Icon(Icons.delivery_dining_rounded,
                            size: 13, color: Color(0xFF9E9E9E)),
                      if (!isDelivered)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle, color: _color),
                        ),
                      const SizedBox(width: 5),
                      Text(
                        order.status.label,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _color),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Items ────────────────────────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Column(
              children: order.items
                  .map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Text(item.menuItem.imageAsset,
                                style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text('×${item.quantity}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.menuItem.name,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xDEFFFFFF)),
                              ),
                            ),
                            Text('${item.menuItem.prepTime}m',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6B6B8A))),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),

          // ── Action: "Olib ketildi" tugmasi (faqat ready uchun) ──────────
          if (order.status == OrderStatus.ready)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF9E9E9E).withValues(alpha: 0.12),
                    foregroundColor: const Color(0xFF9E9E9E),
                    side: const BorderSide(
                        color: Color(0xFF9E9E9E), width: 1),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.delivery_dining_rounded, size: 18),
                  label: const Text('Olib ketildi',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700)),
                  onPressed: () =>
                      ref.read(ordersProvider.notifier).markDelivered(order.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
