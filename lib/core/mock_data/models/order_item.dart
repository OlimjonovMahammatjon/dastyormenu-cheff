import 'menu_item.dart';

class OrderItem {
  final String id;
  final MenuItem menuItem;
  final int quantity;
  final String? specialInstructions;

  const OrderItem({
    required this.id,
    required this.menuItem,
    required this.quantity,
    this.specialInstructions,
  });
}
