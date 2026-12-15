class ChatMessageModel {
  final String id;
  final String text;
  final bool isFromUser; // true = customer, false = waiter
  final DateTime timestamp;
  final Map<String, dynamic>? orderDraft;

  /// null = normal text bubble
  /// 'summary' = running cart summary card (after items are added)
  /// 'bill' = final bill card with the Confirm Order button
  final String? card;

  ChatMessageModel({
    required this.id,
    required this.text,
    required this.isFromUser,
    required this.timestamp,
    this.orderDraft,
    this.card,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map, String id) {
    return ChatMessageModel(
      id: id,
      text: map['text'] ?? '',
      isFromUser: map['isFromUser'] ?? true,
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
      orderDraft: map['orderDraft'] != null
          ? Map<String, dynamic>.from(map['orderDraft'])
          : null,
      card: map['card'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isFromUser': isFromUser,
      'timestamp': timestamp.toIso8601String(),
      'orderDraft': orderDraft,
      'card': card,
    };
  }
}