import 'models/models.dart';

const _burger = MenuItem(id: 'mi_001', name: 'Classic Burger',      category: 'Asosiy',    prepTime: 12, imageAsset: '🍔');
const _pizza  = MenuItem(id: 'mi_002', name: 'Margherita Pizza',    category: 'Asosiy',    prepTime: 18, imageAsset: '🍕');
const _salad  = MenuItem(id: 'mi_003', name: 'Caesar Salad',        category: 'Starter',   prepTime: 5,  imageAsset: '🥗');
const _pasta  = MenuItem(id: 'mi_004', name: 'Spaghetti Carbonara', category: 'Asosiy',    prepTime: 15, imageAsset: '🍝');
const _soup   = MenuItem(id: 'mi_005', name: 'Tomato Soup',         category: 'Starter',   prepTime: 8,  imageAsset: '🍲');
const _steak  = MenuItem(id: 'mi_006', name: 'Grilled Steak',       category: 'Asosiy',    prepTime: 22, imageAsset: '🥩');
const _ice    = MenuItem(id: 'mi_007', name: 'Ice Cream Sundae',    category: 'Shirinlik', prepTime: 4,  imageAsset: '🍨');
const _wings  = MenuItem(id: 'mi_008', name: 'Buffalo Wings',       category: 'Starter',   prepTime: 14, imageAsset: '🍗');

List<Order> seedOrders() {
  final now = DateTime.now();
  return [
    // ── PENDING ──────────────────────────────────────────────────────────────
    Order(
      id: 'ord_001', tableNumber: 3, status: OrderStatus.pending,
      createdAt: now.subtract(const Duration(minutes: 2)),
      items: [
        const OrderItem(id: 'oi_001', menuItem: _burger, quantity: 2),
        const OrderItem(id: 'oi_002', menuItem: _salad,  quantity: 1, specialInstructions: 'Krutonsiz'),
      ],
    ),
    Order(
      id: 'ord_002', tableNumber: 7, status: OrderStatus.pending,
      createdAt: now.subtract(const Duration(minutes: 8)),
      items: [
        const OrderItem(id: 'oi_003', menuItem: _pizza, quantity: 1),
        const OrderItem(id: 'oi_004', menuItem: _soup,  quantity: 2),
      ],
    ),
    Order(
      id: 'ord_003', tableNumber: 12, status: OrderStatus.pending,
      createdAt: now.subtract(const Duration(minutes: 25)),
      items: [
        const OrderItem(id: 'oi_005', menuItem: _steak, quantity: 1, specialInstructions: 'O\'rta pishgan'),
        const OrderItem(id: 'oi_006', menuItem: _salad, quantity: 1),
      ],
    ),
    // ── COOKING ──────────────────────────────────────────────────────────────
    Order(
      id: 'ord_004', tableNumber: 5, status: OrderStatus.cooking,
      createdAt: now.subtract(const Duration(minutes: 10)),
      items: [
        const OrderItem(id: 'oi_007', menuItem: _pasta, quantity: 2),
        const OrderItem(id: 'oi_008', menuItem: _wings, quantity: 1),
      ],
    ),
    Order(
      id: 'ord_005', tableNumber: 9, status: OrderStatus.cooking,
      createdAt: now.subtract(const Duration(minutes: 22)),
      items: [
        const OrderItem(id: 'oi_009', menuItem: _pizza,  quantity: 2),
        const OrderItem(id: 'oi_010', menuItem: _burger, quantity: 1, specialInstructions: 'Qo\'shimcha pishloq, marinad yo\'q'),
      ],
    ),
    // ── READY ─────────────────────────────────────────────────────────────────
    Order(
      id: 'ord_006', tableNumber: 2, status: OrderStatus.ready,
      createdAt: now.subtract(const Duration(minutes: 18)),
      items: [
        const OrderItem(id: 'oi_011', menuItem: _soup, quantity: 1),
        const OrderItem(id: 'oi_012', menuItem: _ice,  quantity: 3),
      ],
    ),
    Order(
      id: 'ord_007', tableNumber: 11, status: OrderStatus.ready,
      createdAt: now.subtract(const Duration(minutes: 30)),
      items: [
        const OrderItem(id: 'oi_013', menuItem: _steak, quantity: 2),
        const OrderItem(id: 'oi_014', menuItem: _wings, quantity: 2),
      ],
    ),
    // ── DELIVERED ─────────────────────────────────────────────────────────────
    Order(
      id: 'ord_008', tableNumber: 1, status: OrderStatus.delivered,
      createdAt: now.subtract(const Duration(minutes: 45)),
      items: [
        const OrderItem(id: 'oi_015', menuItem: _burger, quantity: 3),
        const OrderItem(id: 'oi_016', menuItem: _soup,   quantity: 2),
      ],
    ),
    Order(
      id: 'ord_009', tableNumber: 6, status: OrderStatus.delivered,
      createdAt: now.subtract(const Duration(minutes: 60)),
      items: [
        const OrderItem(id: 'oi_017', menuItem: _pizza, quantity: 2),
        const OrderItem(id: 'oi_018', menuItem: _ice,   quantity: 4),
      ],
    ),
    Order(
      id: 'ord_010', tableNumber: 8, status: OrderStatus.delivered,
      createdAt: now.subtract(const Duration(minutes: 90)),
      items: [
        const OrderItem(id: 'oi_019', menuItem: _steak, quantity: 1, specialInstructions: 'Yaxshi pishgan'),
        const OrderItem(id: 'oi_020', menuItem: _salad, quantity: 2),
        const OrderItem(id: 'oi_021', menuItem: _pasta, quantity: 1),
      ],
    ),
  ];
}
