import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import 'auth_provider.dart';
import 'cart_provider.dart';

final orderServiceProvider = Provider<OrderService>((ref) => OrderService());

final userOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  return userAsync.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return ref.watch(orderServiceProvider).getUserOrders(user.uid);
    },
    loading: () => const Stream.empty(),
    error: (_, _) => const Stream.empty(),
  );
});

final orderByIdProvider = StreamProvider.family<OrderModel, String>((ref, orderId) {
  return ref.watch(orderServiceProvider).getOrderById(orderId);
});

final liveOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  return ref.watch(orderServiceProvider).getLiveOrders();
});

final allOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  return ref.watch(orderServiceProvider).getAllOrders();
});

class OrderController extends StateNotifier<AsyncValue<void>> {
  final OrderService _orderService;
  final Ref _ref;

  OrderController(this._orderService, this._ref) : super(const AsyncValue.data(null));

  Future<String?> placeOrder({
    required String userId,
    required String userName,
    required String userPhone,
    required String address,
  }) async {
    state = const AsyncValue.loading();
    try {
      final cartItems = _ref.read(cartProvider);
      final orderId = await _orderService.placeOrder(
        userId: userId,
        userName: userName,
        userPhone: userPhone,
        address: address,
        cartItems: cartItems,
      );
      _ref.read(cartProvider.notifier).clear();
      state = const AsyncValue.data(null);
      return orderId;
    } catch (e, st) {
      state = AsyncValue.error(e.toString(), st);
      return null;
    }
  }

  Future<void> updateStatus(String orderId, String status) async {
    await _orderService.updateOrderStatus(orderId, status);
  }

  Future<void> cancelOrder(String orderId) async {
    await _orderService.cancelOrder(orderId);
  }
}

final orderControllerProvider =
StateNotifierProvider<OrderController, AsyncValue<void>>((ref) {
  return OrderController(ref.watch(orderServiceProvider), ref);
});