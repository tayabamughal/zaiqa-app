import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item_model.dart';
import '../models/menu_item_model.dart';

class CartNotifier extends StateNotifier<List<CartItemModel>> {
  CartNotifier() : super([]);

  void addItem(MenuItemModel menuItem, {int quantity = 1, String? note}) {
    final existingIndex = state.indexWhere((c) => c.menuItem.id == menuItem.id);

    if (existingIndex != -1) {
      final existing = state[existingIndex];
      final updated = existing.copyWith(quantity: existing.quantity + quantity);
      state = [
        ...state.sublist(0, existingIndex),
        updated,
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      state = [...state, CartItemModel(menuItem: menuItem, quantity: quantity, note: note)];
    }
  }

  void updateQuantity(String menuItemId, int quantity) {
    if (quantity <= 0) {
      removeItem(menuItemId);
      return;
    }
    state = state
        .map((c) => c.menuItem.id == menuItemId ? c.copyWith(quantity: quantity) : c)
        .toList();
  }

  void increment(String menuItemId) {
    final item = state.firstWhere((c) => c.menuItem.id == menuItemId);
    updateQuantity(menuItemId, item.quantity + 1);
  }

  void decrement(String menuItemId) {
    final item = state.firstWhere((c) => c.menuItem.id == menuItemId);
    updateQuantity(menuItemId, item.quantity - 1);
  }

  void updateNote(String menuItemId, String? note) {
    state = state
        .map((c) => c.menuItem.id == menuItemId ? c.copyWith(note: note) : c)
        .toList();
  }

  void removeItem(String menuItemId) {
    state = state.where((c) => c.menuItem.id != menuItemId).toList();
  }

  void clear() {
    state = [];
  }

  /// Merges AI-parsed order items (id + quantity only) into the cart.
  /// Prices always come from the live menu list passed in, never from AI.
  void addFromAiItems(
      List<({String itemId, int quantity})> aiItems,
      List<MenuItemModel> liveMenu,
      ) {
    for (final aiItem in aiItems) {
      final menuItem = liveMenu.where((m) => m.id == aiItem.itemId).firstOrNull;
      if (menuItem != null && menuItem.isAvailable) {
        addItem(menuItem, quantity: aiItem.quantity);
      }
    }
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItemModel>>((ref) {
  return CartNotifier();
});

final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold<double>(0, (sum, item) => sum + item.subtotal);
});

final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold<int>(0, (sum, item) => sum + item.quantity);
});

final isCartEmptyProvider = Provider<bool>((ref) {
  return ref.watch(cartProvider).isEmpty;
});