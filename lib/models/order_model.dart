class OrderItemEntry {
  final String itemId;
  final String name;
  final double price;
  final int quantity;
  final String? note;

  OrderItemEntry({
    required this.itemId,
    required this.name,
    required this.price,
    required this.quantity,
    this.note,
  });

  double get subtotal => price * quantity;

  factory OrderItemEntry.fromMap(Map<String, dynamic> map) {
    return OrderItemEntry(
      itemId: map['itemId'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 0,
      note: map['note'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'note': note,
      'subtotal': subtotal,
    };
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String address;
  final List<OrderItemEntry> items;
  final double total;
  final String status; // 'received', 'preparing', 'ready', 'delivered', 'cancelled'
  final String paymentMethod; // 'cod'
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.address,
    required this.items,
    required this.total,
    this.status = 'received',
    this.paymentMethod = 'cod',
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userPhone: map['userPhone'] ?? '',
      address: map['address'] ?? '',
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemEntry.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      total: (map['total'] ?? 0).toDouble(),
      status: map['status'] ?? 'received',
      paymentMethod: map['paymentMethod'] ?? 'cod',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'address': address,
      'items': items.map((e) => e.toMap()).toList(),
      'total': total,
      'status': status,
      'paymentMethod': paymentMethod,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  OrderModel copyWith({
    String? status,
  }) {
    return OrderModel(
      id: id,
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      address: address,
      items: items,
      total: total,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      createdAt: createdAt,
    );
  }
}