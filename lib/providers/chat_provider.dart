import 'package:flutter/foundation.dart' show debugPrint;
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message_model.dart';
import '../models/menu_item_model.dart';
import '../services/ai_service.dart';
import 'cart_provider.dart';
import 'menu_provider.dart';

final aiServiceProvider = Provider<AiService>((ref) => AiService());

const String waiterGreeting =
    "Welcome! I'm your waiter today. Here is our menu. Pick anything you like, or just tell me what you feel like eating.";

class ChatState {
  final List<ChatMessageModel> messages;
  final bool isLoading;
  final String? error;

  ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChatController extends StateNotifier<ChatState> {
  final AiService _aiService;
  final Ref _ref;
  int _idCounter = 0;

  ChatController(this._aiService, this._ref) : super(ChatState()) {
    _addGreeting();
  }

  String _nextId() => '${DateTime.now().millisecondsSinceEpoch}_${_idCounter++}';


  void _addMessage({
    required String text,
    required bool isFromUser,
    String? card,
    Map<String, dynamic>? orderDraft,
  }) {
    final message = ChatMessageModel(
      id: _nextId(),
      text: text,
      isFromUser: isFromUser,
      timestamp: DateTime.now(),
      card: card,
      orderDraft: orderDraft,
    );
    state = state.copyWith(messages: [...state.messages, message]);
  }

  void _addGreeting() {
    _addMessage(text: waiterGreeting, isFromUser: false);
    _addMessage(text: '', isFromUser: false, card: 'menu');
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isLoading) return;

    _addMessage(text: trimmed, isFromUser: true);
    state = state.copyWith(isLoading: true, error: null);

    try {
      final menuAsync = _ref.read(menuItemsProvider);
      final List<MenuItemModel> menu = menuAsync.maybeWhen(
        data: (items) => items,
        orElse: () => <MenuItemModel>[],
      );

      if (menu.isEmpty) {
        state = state.copyWith(isLoading: false);
        _addMessage(
          text: 'The menu is not available right now. Please try again shortly.',
          isFromUser: false,
        );
        return;
      }

      // Card messages are not part of the conversation text
      final history = state.messages
          .where((m) => m.card == null && m.text.isNotEmpty)
          .map((m) => {
        'role': m.isFromUser ? 'user' : 'assistant',
        'text': m.text,
      })
          .toList();

      final result = await _aiService.parseOrder(
        message: trimmed,
        menu: menu,
        chatHistory: history,
      );

      state = state.copyWith(isLoading: false);

      if (result.reply.isNotEmpty) {
        _addMessage(text: result.reply, isFromUser: false);
      }

      // The full menu card, if the customer asked for the menu
      if (result.showMenu) {
        _addMessage(text: '', isFromUser: false, card: 'menu');
      }

      // Item cards (for example "show me burgers")
      final shownIds = result.showItemIds
          .where((id) => menu.any((m) => m.id == id && m.isAvailable))
          .toList();
      if (shownIds.isNotEmpty && !result.showMenu) {
        _addMessage(
          text: '',
          isFromUser: false,
          card: 'items',
          orderDraft: {'itemIds': shownIds},
        );
      }

      // Add the items the customer agreed to order to the cart.
      // Prices always come from the live menu, never from the AI.
      var addedAny = false;
      if (!result.needsClarification) {
        final cartNotifier = _ref.read(cartProvider.notifier);
        for (final aiItem in result.items) {
          final menuItem = menu.firstWhereOrNull((m) => m.id == aiItem.itemId);
          if (menuItem == null || !menuItem.isAvailable) continue;

          final note = aiItem.note.trim();
          final existing = _ref
              .read(cartProvider)
              .firstWhereOrNull((c) => c.menuItem.id == menuItem.id);

          cartNotifier.addItem(
            menuItem,
            quantity: aiItem.quantity,
            note: note.isEmpty ? null : note,
          );

          // Same item added again with a new request: keep both notes
          if (existing != null && note.isNotEmpty) {
            final combined = [
              if ((existing.note ?? '').isNotEmpty) existing.note!,
              note,
            ].join(' | ');
            cartNotifier.updateNote(menuItem.id, combined);
          }
          addedAny = true;
        }
      }

      // Running summary after items are added, or the final bill when the
      // customer is done. Totals come from the cart, never from the AI.
      if (result.showTotal) {
        if (_ref.read(cartProvider).isEmpty) {
          _addMessage(
            text: 'Your cart is empty right now. What would you like to order?',
            isFromUser: false,
          );
        } else {
          _addMessage(text: '', isFromUser: false, card: 'bill');
        }
      } else if (addedAny) {
        _addMessage(text: '', isFromUser: false, card: 'summary');
      }
    } catch (e) {
      debugPrint('AI ERROR: $e');

      state = state.copyWith(isLoading: false, error: e.toString());
      _addMessage(
        text: "Sorry, I couldn't catch that. Please try again in a moment.",
        isFromUser: false,
      );
    }
  }

  void clearChat() {
    state = ChatState();
    _addGreeting();
  }
}

final chatProvider = StateNotifierProvider<ChatController, ChatState>((ref) {
  return ChatController(ref.watch(aiServiceProvider), ref);
});
