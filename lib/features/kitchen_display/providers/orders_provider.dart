import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock_data/models/models.dart';
import '../../../core/mock_data/mock_orders.dart';

class OrdersNotifier extends StateNotifier<List<Order>> {
  OrdersNotifier() : super(seedOrders());

  void startCooking(String id) => _update(id, OrderStatus.cooking);
  void markReady(String id)    => _update(id, OrderStatus.ready);
  void markDelivered(String id) => _update(id, OrderStatus.delivered);

  void _update(String id, OrderStatus status) {
    state = [
      for (final o in state)
        if (o.id == id) o.copyWith(status: status) else o,
    ];
  }

  Order? getOrder(String id) {
    try { return state.firstWhere((o) => o.id == id); }
    catch (_) { return null; }
  }
}

final ordersProvider =
    StateNotifierProvider<OrdersNotifier, List<Order>>((_) => OrdersNotifier());

final pendingOrdersProvider = Provider<List<Order>>(
    (ref) => ref.watch(ordersProvider).where((o) => o.status == OrderStatus.pending).toList());

final cookingOrdersProvider = Provider<List<Order>>(
    (ref) => ref.watch(ordersProvider).where((o) => o.status == OrderStatus.cooking).toList());

final readyOrdersProvider = Provider<List<Order>>(
    (ref) => ref.watch(ordersProvider).where((o) => o.status == OrderStatus.ready).toList());

final deliveredOrdersProvider = Provider<List<Order>>(
    (ref) => ref.watch(ordersProvider).where((o) => o.status == OrderStatus.delivered).toList());
