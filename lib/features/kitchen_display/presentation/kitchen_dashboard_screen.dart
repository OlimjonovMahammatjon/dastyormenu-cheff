import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock_data/models/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/orders_provider.dart';
import '../providers/connection_provider.dart';
import '../../notifications/notification_service.dart';

class KitchenDashboardScreen extends ConsumerStatefulWidget {
  const KitchenDashboardScreen({super.key});

  @override
  ConsumerState<KitchenDashboardScreen> createState() =>
      _KitchenDashboardScreenState();
}

class _KitchenDashboardScreenState
    extends ConsumerState<KitchenDashboardScreen> {
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _clockTimer =
        Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  String _fmt(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(pendingOrdersProvider);
    final cooking = ref.watch(cookingOrdersProvider);
    final ready   = ref.watch(readyOrdersProvider);
    final isOnline = ref.watch(isOnlineProvider);

    return Scaffold(
      backgroundColor: AppTheme.headerBackground,
      body: SafeArea(
        child: Column(
          children: [
            _DashHeader(now: _now, fmt: _fmt, isOnline: isOnline),
            // Stats row
            _StatsRow(
              pending: pending.length,
              cooking: cooking.length,
              ready: ready.length,
            ),
            const SizedBox(height: 8),
            // Kanban columns
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _KanbanColumn(
                      title: 'Yangi',
                      count: pending.length,
                      accent: AppTheme.pending,
                      icon: Icons.fiber_new_rounded,
                      orders: pending,
                      actionLabel: 'Boshlash',
                      actionColor: AppTheme.cooking,
                      onAction: (id) =>
                          ref.read(ordersProvider.notifier).startCooking(id),
                    ),
                    const SizedBox(width: 8),
                    _KanbanColumn(
                      title: 'Tayyorlanmoqda',
                      count: cooking.length,
                      accent: AppTheme.cooking,
                      icon: Icons.local_fire_department_rounded,
                      orders: cooking,
                      actionLabel: 'Tayyor',
                      actionColor: AppTheme.ready,
                      onAction: (id) {
                        final order = ref
                            .read(ordersProvider)
                            .firstWhere((o) => o.id == id);
                        ref.read(ordersProvider.notifier).markReady(id);
                        NotificationService.showReadyBanner(
                            context, order.tableNumber);
                      },
                    ),
                    const SizedBox(width: 8),
                    _KanbanColumn(
                      title: 'Tayyor',
                      count: ready.length,
                      accent: AppTheme.ready,
                      icon: Icons.check_circle_rounded,
                      orders: ready,
                      actionLabel: '',
                      actionColor: Colors.transparent,
                      onAction: null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
class _DashHeader extends ConsumerWidget {
  final DateTime now;
  final String Function(DateTime) fmt;
  final bool isOnline;
  const _DashHeader(
      {required this.now, required this.fmt, required this.isOnline});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 52,
      color: AppTheme.cardBackground,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.restaurant, color: AppTheme.cooking, size: 22),
          const SizedBox(width: 8),
          const Text(
            'Dastyor Kitchen',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          const Spacer(),
          Text(
            fmt(now),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFFB0B0C8),
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () =>
                ref.read(isOnlineProvider.notifier).state = !isOnline,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isOnline
                    ? AppTheme.ready.withValues(alpha: 0.15)
                    : AppTheme.delayed.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isOnline ? AppTheme.ready : AppTheme.delayed,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isOnline ? AppTheme.ready : AppTheme.delayed,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isOnline ? 'Online' : 'Offline',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isOnline ? AppTheme.ready : AppTheme.delayed,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats row ─────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int pending, cooking, ready;
  const _StatsRow(
      {required this.pending, required this.cooking, required this.ready});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.columnBackground,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _StatChip(label: 'Yangi', count: pending, color: AppTheme.pending),
          const SizedBox(width: 8),
          _StatChip(
              label: 'Tayyorlanmoqda', count: cooking, color: AppTheme.cooking),
          const SizedBox(width: 8),
          _StatChip(label: 'Tayyor', count: ready, color: AppTheme.ready),
          const Spacer(),
          Text(
            'Jami: ${pending + cooking + ready}',
            style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B6B8A),
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _StatChip(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 5),
          Text(
            '$label: $count',
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

// ── Kanban Column ─────────────────────────────────────────────────────────────
class _KanbanColumn extends StatelessWidget {
  final String title;
  final int count;
  final Color accent;
  final IconData icon;
  final List<Order> orders;
  final String actionLabel;
  final Color actionColor;
  final void Function(String)? onAction;

  const _KanbanColumn({
    required this.title,
    required this.count,
    required this.accent,
    required this.icon,
    required this.orders,
    required this.actionLabel,
    required this.actionColor,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          // Column header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(icon, color: accent, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accent),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Cards list
          Expanded(
            child: orders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_rounded,
                            size: 32, color: accent.withValues(alpha: 0.2)),
                        const SizedBox(height: 6),
                        Text('Bo\'sh',
                            style: TextStyle(
                                color: accent.withValues(alpha: 0.3),
                                fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, i) => _OrderCard(
                      order: orders[i],
                      onAction: onAction,
                      actionLabel: actionLabel,
                      actionColor: actionColor,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────
class _OrderCard extends StatefulWidget {
  final Order order;
  final void Function(String)? onAction;
  final String actionLabel;
  final Color actionColor;

  const _OrderCard({
    required this.order,
    required this.onAction,
    required this.actionLabel,
    required this.actionColor,
  });

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  late Timer _timer;
  late Duration _elapsed;

  @override
  void initState() {
    super.initState();
    _elapsed = DateTime.now().difference(widget.order.createdAt);
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() =>
            _elapsed = DateTime.now().difference(widget.order.createdAt));
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  bool get _isDelayed =>
      _elapsed.inMinutes >= AppConstants.delayThresholdMinutes;

  String get _elapsedLabel {
    final m = _elapsed.inMinutes;
    if (m < 1) return 'Hozirgina';
    if (m < 60) return '${m}d';
    return '${_elapsed.inHours}s ${m % 60}d';
  }

  Color get _borderColor {
    if (_isDelayed) return AppTheme.delayed;
    switch (widget.order.status) {
      case OrderStatus.ready:
        return AppTheme.ready;
      case OrderStatus.cooking:
        return AppTheme.cooking;
      case OrderStatus.pending:
        return AppTheme.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border:
            Border.all(color: _borderColor.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Table + time
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _borderColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${widget.order.tableNumber}-stol',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _borderColor,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  _isDelayed
                      ? Icons.warning_amber_rounded
                      : Icons.access_time_rounded,
                  size: 12,
                  color: _isDelayed
                      ? AppTheme.delayed
                      : const Color(0xFF6B6B8A),
                ),
                const SizedBox(width: 3),
                Text(
                  _elapsedLabel,
                  style: TextStyle(
                    fontSize: 11,
                    color: _isDelayed
                        ? AppTheme.delayed
                        : const Color(0xFF6B6B8A),
                    fontWeight: _isDelayed
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Items
            ...widget.order.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.menuItem.imageAsset,
                          style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.quantity}x ${item.menuItem.name}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xDEFFFFFF),
                                  fontWeight: FontWeight.w500),
                            ),
                            if (item.specialInstructions != null)
                              Text(
                                '⚠ ${item.specialInstructions}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.cooking,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
            // Action button
            if (widget.onAction != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 36,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        widget.actionColor.withValues(alpha: 0.18),
                    foregroundColor: widget.actionColor,
                    side: BorderSide(
                        color: widget.actionColor.withValues(alpha: 0.4)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => widget.onAction!(widget.order.id),
                  child: Text(
                    widget.actionLabel,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
