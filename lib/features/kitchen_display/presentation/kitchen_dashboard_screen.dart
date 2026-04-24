import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock_data/models/models.dart';
import '../../../core/theme/app_theme.dart';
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
    extends ConsumerState<KitchenDashboardScreen>
    with SingleTickerProviderStateMixin {
  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _tabController?.dispose();
    super.dispose();
  }

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}:'
      '${dt.second.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final tab = _tabController;
    if (tab == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final pending = ref.watch(pendingOrdersProvider);
    final cooking = ref.watch(cookingOrdersProvider);
    final ready = ref.watch(readyOrdersProvider);
    final isOnline = ref.watch(isOnlineProvider);

    // Combine pending + cooking into "active"
    final active = [...pending, ...cooking]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final counts = [active.length, ready.length];

    return Scaffold(
      backgroundColor: AppTheme.headerBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                color: AppTheme.cardBackground,
                border: Border(
                  bottom: BorderSide(color: Color(0xFF2A2A3E), width: 1),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.restaurant, color: AppTheme.cooking, size: 20),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text('Dastyor Kitchen',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                  const Spacer(),
                  Text(_fmt(_now),
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB0B0C8),
                          fontFeatures: [FontFeature.tabularFigures()])),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () =>
                        ref.read(isOnlineProvider.notifier).state = !isOnline,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isOnline
                            ? AppTheme.ready.withValues(alpha: 0.15)
                            : AppTheme.delayed.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: isOnline ? AppTheme.ready : AppTheme.delayed),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isOnline ? AppTheme.ready : AppTheme.delayed,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isOnline ? 'Online' : 'Offline',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isOnline ? AppTheme.ready : AppTheme.delayed),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Tab Bar ────────────────────────────────────────────────────
            Container(
              color: AppTheme.columnBackground,
              child: TabBar(
                controller: tab,
                indicatorColor: AppTheme.cooking,
                indicatorWeight: 3,
                labelColor: AppTheme.cooking,
                unselectedLabelColor: const Color(0xFF6B6B8A),
                labelStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                unselectedLabelStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.restaurant_menu_rounded, size: 16),
                        const SizedBox(width: 6),
                        const Text('Yangi'),
                        const SizedBox(width: 6),
                        _Badge(count: counts[0], color: AppTheme.cooking),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 16),
                        const SizedBox(width: 6),
                        const Text('Tayyor'),
                        const SizedBox(width: 6),
                        _Badge(count: counts[1], color: AppTheme.ready),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Tab Views ──────────────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: tab,
                children: [
                  _OrderListWithDynamicButton(
                    orders: active,
                    emptyLabel: 'Yangi buyurtma yo\'q',
                    emptyColor: AppTheme.cooking,
                  ),
                  _OrderList(
                    orders: ready,
                    emptyLabel: 'Tayyor buyurtma yo\'q',
                    emptyColor: AppTheme.ready,
                    actionLabel: '',
                    actionColor: Colors.transparent,
                    actionIcon: Icons.check,
                    onAction: null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Badge ─────────────────────────────────────────────────────────────────────
class _Badge extends StatelessWidget {
  final int count;
  final Color color;
  const _Badge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$count',
          style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

// ── Order List with Dynamic Button ───────────────────────────────────────────
class _OrderListWithDynamicButton extends ConsumerWidget {
  final List<Order> orders;
  final String emptyLabel;
  final Color emptyColor;

  const _OrderListWithDynamicButton({
    required this.orders,
    required this.emptyLabel,
    required this.emptyColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded,
                size: 56, color: emptyColor.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Text(emptyLabel,
                style: TextStyle(
                    color: emptyColor.withValues(alpha: 0.4), fontSize: 15)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final order = orders[i];
        final isPending = order.status == OrderStatus.pending;
        
        return _OrderCard(
          order: order,
          actionLabel: isPending ? 'Boshlash' : 'Tayyor',
          actionColor: isPending ? AppTheme.cooking : AppTheme.ready,
          actionIcon: isPending ? Icons.play_arrow_rounded : Icons.check_rounded,
          onAction: (id) {
            if (isPending) {
              // Boshlash bosildi - cooking ga o'tkazish
              ref.read(ordersProvider.notifier).startCooking(id);
            } else {
              // Tayyor bosildi - ready ga o'tkazish
              final ord = ref.read(ordersProvider).firstWhere((o) => o.id == id);
              ref.read(ordersProvider.notifier).markReady(id);
              NotificationService.showReadyBanner(context, ord.tableNumber);
            }
          },
        );
      },
    );
  }
}

// ── Order List (for Ready tab) ────────────────────────────────────────────────
class _OrderList extends StatelessWidget {
  final List<Order> orders;
  final String emptyLabel;
  final Color emptyColor;
  final String actionLabel;
  final Color actionColor;
  final IconData actionIcon;
  final void Function(String)? onAction;

  const _OrderList({
    required this.orders,
    required this.emptyLabel,
    required this.emptyColor,
    required this.actionLabel,
    required this.actionColor,
    required this.actionIcon,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded,
                size: 56, color: emptyColor.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Text(emptyLabel,
                style: TextStyle(
                    color: emptyColor.withValues(alpha: 0.4), fontSize: 15)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _OrderCard(
        order: orders[i],
        actionLabel: actionLabel,
        actionColor: actionColor,
        actionIcon: actionIcon,
        onAction: onAction,
      ),
    );
  }
}

// ── Order Card ────────────────────────────────────────────────────────────────
class _OrderCard extends StatefulWidget {
  final Order order;
  final String actionLabel;
  final Color actionColor;
  final IconData actionIcon;
  final void Function(String)? onAction;

  const _OrderCard({
    required this.order,
    required this.actionLabel,
    required this.actionColor,
    required this.actionIcon,
    required this.onAction,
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

  bool get _isDelayed => _elapsed.inMinutes >= 20;

  String get _elapsedLabel {
    final m = _elapsed.inMinutes;
    if (m < 1) return 'Hozirgina';
    if (m < 60) return '$m daqiqa';
    return '${_elapsed.inHours}s ${m % 60}d';
  }

  Color get _accentColor {
    if (_isDelayed) return AppTheme.delayed;
    switch (widget.order.status) {
      case OrderStatus.ready:
        return AppTheme.ready;
      case OrderStatus.cooking:
        return AppTheme.cooking;
      case OrderStatus.pending:
        return AppTheme.pending;
      case OrderStatus.delivered:
        return const Color(0xFF9E9E9E);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accentColor.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _accentColor.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row ────────────────────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _accentColor.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.table_restaurant_rounded,
                          size: 16, color: _accentColor),
                      const SizedBox(width: 6),
                      Text('${widget.order.tableNumber}-stol',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: _accentColor)),
                    ],
                  ),
                ),
                const Spacer(),
                Text('#${widget.order.id.replaceAll('ord_', '')}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B6B8A))),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _isDelayed
                        ? AppTheme.delayed.withValues(alpha: 0.12)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isDelayed
                            ? Icons.warning_amber_rounded
                            : Icons.access_time_rounded,
                        size: 13,
                        color: _isDelayed
                            ? AppTheme.delayed
                            : const Color(0xFF6B6B8A),
                      ),
                      const SizedBox(width: 4),
                      Text(_elapsedLabel,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  _isDelayed ? FontWeight.w700 : FontWeight.normal,
                              color: _isDelayed
                                  ? AppTheme.delayed
                                  : const Color(0xFF6B6B8A))),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(color: Color(0xFF2A2A3E), height: 1),
            const SizedBox(height: 10),

            // ── Items ──────────────────────────────────────────────────────
            ...widget.order.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(item.menuItem.imageAsset,
                              style: const TextStyle(fontSize: 18)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.1),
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
                                  child: Text(item.menuItem.name,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xEEFFFFFF))),
                                ),
                                Text('${item.menuItem.prepTime}m',
                                    style: const TextStyle(
                                        fontSize: 11, color: Color(0xFF6B6B8A))),
                              ],
                            ),
                            if (item.specialInstructions != null) ...[
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.cooking.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: AppTheme.cooking.withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.info_outline,
                                        size: 12, color: AppTheme.cooking),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(item.specialInstructions!,
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: AppTheme.cooking,
                                              fontStyle: FontStyle.italic)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                )),

            // ── Action button ──────────────────────────────────────────────
            if (widget.onAction != null) ...[
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.actionColor.withValues(alpha: 0.15),
                    foregroundColor: widget.actionColor,
                    side: BorderSide(
                        color: widget.actionColor.withValues(alpha: 0.5),
                        width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: Icon(widget.actionIcon, size: 20),
                  label: Text(widget.actionLabel,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  onPressed: () => widget.onAction!(widget.order.id),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
