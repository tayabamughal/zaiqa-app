import 'menu_item_model.dart';

class CartItemModel {
  final MenuItemModel menuItem;
  final int quantity;
  final String? note; // e.g. "extra spicy", "no onions"

  CartItemModel({
    required this.menuItem,
    required this.quantity,
    this.note,
  });

  double get subtotal => menuItem.price * quantity;

  CartItemModel copyWith({
    int? quantity,
    String? note,
  }) {
    return CartItemModel(
      menuItem: menuItem,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': menuItem.id,
      'name': menuItem.name,
      'price': menuItem.price,
      'quantity': quantity,
      'note': note,
      'subtotal': subtotal,
    };
  }
}