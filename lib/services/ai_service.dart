import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../models/menu_item_model.dart';

class AiService {
  static const String _endpoint = 'https://zaiqabackend.vercel.app/api/parse-order';


  Future<AiOrderResult> parseOrder({
    required String message,
    required List<MenuItemModel> menu,
    required List<Map<String, dynamic>> chatHistory,
  }) async {
    // Login token: the backend only answers signed-in users.
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) {
      throw Exception('Please log in again.');
    }

    final response = await http
        .post(
      Uri.parse(_endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'message': message,
        'menu': menu
            .where((m) => m.isAvailable)
            .map((m) => {
          'id': m.id,
          'name': m.name,
          'price': m.price,
          'description': m.description,
          'tags': m.tags,
        })
            .toList(),
        'history': chatHistory,
      }),
    )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode == 429) {
      throw Exception('Too many messages. Please wait a moment.');
    }
    if (response.statusCode != 200) {
      throw Exception('AI backend ${response.statusCode}: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return AiOrderResult.fromMap(data);
  }
}

class AiOrderResult {
  final String reply; // what the waiter says in the chat
  final bool needsClarification;
  final bool showTotal; // customer asked for the bill / said "that's all"
  final bool showMenu; // customer asked to see the menu
  final List<String> showItemIds; // items to show as cards (e.g. "show me burgers")
  final List<AiOrderItem> items;

  AiOrderResult({
    required this.reply,
    required this.needsClarification,
    required this.showTotal,
    required this.showMenu,
    required this.showItemIds,
    required this.items,
  });

  factory AiOrderResult.fromMap(Map<String, dynamic> map) {
    return AiOrderResult(
      reply: map['reply'] ?? '',
      needsClarification: map['needsClarification'] ?? false,
      showTotal: map['showTotal'] ?? false,
      showMenu: map['showMenu'] ?? false,
      showItemIds: (map['showItemIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => AiOrderItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class AiOrderItem {
  final String itemId;
  final String name;
  final int quantity;
  final String note; // kitchen request, e.g. "no onion"; empty if none

  AiOrderItem({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.note,
  });

  factory AiOrderItem.fromMap(Map<String, dynamic> map) {
    return AiOrderItem(
      itemId: map['itemId'] ?? '',
      name: map['name'] ?? '',
      quantity: map['quantity'] ?? 1,
      note: (map['note'] ?? '').toString(),
    );
  }
}