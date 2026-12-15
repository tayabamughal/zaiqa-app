import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../models/menu_item_model.dart';
import 'menu_service.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final MenuService _menuService = MenuService();

  CollectionReference get _orders => _firestore.collection('orders');

  /// Recalculates the total from live menu prices (never trusts the
  /// cart's own total) and creates the order.
  Future<String> placeOrder({
    required String userId,
    required String userName,
    required String userPhone,
    required String address,
    required List<CartItemModel> cartItems,
  }) async {
    if (cartItems.isEmpty) {
      throw Exception('Cart is empty');
    }

    final List<OrderItemEntry> verifiedItems = [];
    double verifiedTotal = 0;

    for (final cartItem in cartItems) {
      final MenuItemModel? liveItem =
      await _menuService.getMenuItemById(cartItem.menuItem.id);

      if (liveItem == null) {
        throw Exception('${cartItem.menuItem.name} is no longer available');
      }
      if (!liveItem.isAvailable) {
        throw Exception('${liveItem.name} is currently unavailable');
      }

      final entry = OrderItemEntry(
        itemId: liveItem.id,
        name: liveItem.name,
        price: liveItem.price, // price from DB, not from cart/UI
        quantity: cartItem.quantity,
        note: cartItem.note,
      );

      verifiedItems.add(entry);
      verifiedTotal += entry.subtotal;
    }

    final order = OrderModel(
      id: '',
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      address: address,
      items: verifiedItems,
      total: verifiedTotal,
      status: 'received',
      paymentMethod: 'cod',
      createdAt: DateTime.now(),
    );

    final doc = await _orders.add(order.toMap());
    return doc.id;
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _orders
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Stream<OrderModel> getOrderById(String orderId) {
    return _orders.doc(orderId).snapshots().map((doc) =>
        OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id));
  }

  // For restaurant admin panel: live incoming orders
  Stream<List<OrderModel>> getLiveOrders() {
    return _orders
        .where('status', whereIn: ['received', 'preparing'])
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Stream<List<OrderModel>> getAllOrders() {
    return _orders
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) =>
        OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _orders.doc(orderId).update({'status': status});
  }

  Future<void> cancelOrder(String orderId) async {
    await _orders.doc(orderId).update({'status': 'cancelled'});
  }
}