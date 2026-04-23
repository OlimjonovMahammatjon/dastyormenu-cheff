import 'order_item.dart';

enum OrderStatus { pending, cooking, ready, delivered }

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:   return 'Yangi';
      case OrderStatus.cooking:   return 'Tayyorlanmoqda';
      case OrderStatus.ready:     return 'Tayyor';
      case OrderStatus.delivered: return 'Olib ketilgan';
    }
  }
}

class Order {
  final String id;
  final int tableNumber;
  final OrderStatus status;
  final List<OrderItem> items;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.tableNumber,
    required this.status,
    required this.items,
    required this.createdAt,
  });

  Order copyWith({
    String? id,
    int? tableNumber,
    OrderStatus? status,
    List<OrderItem>? items,
    DateTime? createdAt,
  }) {
    return Order(
      id: id ?? this.id,
      tableNumber: tableNumber ?? this.tableNumber,
      status: status ?? this.status,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
