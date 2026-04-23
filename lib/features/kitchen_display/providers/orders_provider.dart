import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/mock_data/models/models.dart';
import '../../../core/mock_data/mock_orders.dart';

// ---------------------------------------------------------------------------
// Orders state notifier
// ---------------------------------------------------------------------------
class OrdersNotifier extends StateNotifier<List<Order>> {
  OrdersNotifier() : super(seedOrders());

  /// Move an order to [OrderStatus.cooking]
  void startCooking(String orderId) {
    state = [
      for (final order in state)
        if (order.id == orderId)
          order.copyWith(status: OrderStatus.cooking)
        else
          order,
    ];
  }

  /// Move an order to [OrderStatus.ready]
  void markReady(String orderId) {
    state = [
      for (final order in state)
        if (order.id == orderId)
          order.copyWith(status: OrderStatus.ready)
        else
          order,
    ];
  }

  /// Returns the updated order after marking ready (for notification use)
  Order? getOrder(String orderId) {
    try {
      return state.firstWhere((o) => o.id == orderId);
    } catch (_) {
      return null;
    }
  }
}

final ordersProvider =
    StateNotifierProvider<OrdersNotifier, List<Order>>((ref) {
  return OrdersNotifier();
});

// ---------------------------------------------------------------------------
// Derived providers — one per column
// ---------------------------------------------------------------------------
final pendingOrdersProvider = Provider<List<Order>>((ref) {
  return ref
      .watch(ordersProvider)
      .where((o) => o.status == OrderStatus.pending)
      .toList();
});

final cookingOrdersProvider = Provider<List<Order>>((ref) {
  return ref
      .watch(ordersProvider)
      .where((o) => o.status == OrderStatus.cooking)
      .toList();
});

final readyOrdersProvider = Provider<List<Order>>((ref) {
  return ref
      .watch(ordersProvider)
      .where((o) => o.status == OrderStatus.ready)
      .toList();
});
