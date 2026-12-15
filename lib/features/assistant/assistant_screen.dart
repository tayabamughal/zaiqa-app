import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_card.dart';
import '../../models/menu_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/chat_provider.dart';
import '../../services/voice_service.dart';
import 'widgets/bill_card.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/menu_cards.dart';
import 'widgets/mic_button.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final VoiceService _voiceService = VoiceService();
  bool _isListening = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    _textController.clear();
    await ref.read(chatProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  /// Customer tapped an item in a menu card: start talking about it.
  void _askAbout(MenuItemModel item) {
    _send('Tell me about the ${item.name}');
  }

  Future<void> _toggleMic() async {
    if (_isListening) {
      await _voiceService.stopListening();
      setState(() => _isListening = false);
      return;
    }

    setState(() => _isListening = true);
    try {
      await _voiceService.startListening(
        onResult: (text) {
          _textController.text = text;
        },
      );
    } catch (e) {
      setState(() => _isListening = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
      return;
    }

    // Wait for the user to stop talking, then auto-send
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    if (_isListening) {
      setState(() => _isListening = false);
      await _voiceService.stopListening();
      _send(_textController.text);
    }
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final cartCount = ref.watch(cartItemCountProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkText : AppColors.brown;
    final muted = dark ? AppColors.darkMuted : AppColors.muted;
    final accent = dark ? AppColors.orange : AppColors.orangeDeep;

    ref.listen(chatProvider, (_, __) => _scrollToBottom());

    // Bill / summary cards read the live cart, so only the latest one is shown
    final lastCartCardIndex = chatState.messages
        .lastIndexWhere((m) => m.card == 'bill' || m.card == 'summary');

    // Quick buttons only at the very start (greeting + menu card)
    final showQuickReplies =
        chatState.messages.length <= 2 && !chatState.isLoading;
    final extraRows = (showQuickReplies || chatState.isLoading) ? 1 : 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // ---------------- Header pill ----------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: SizedBox(
                    height: 58,
                    child: AppCard(
                      radius: 30,
                      padding: EdgeInsets.zero,
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Back',
                            icon: Icon(Icons.arrow_back_ios_new_rounded,
                                size: 20, color: ink),
                            onPressed: _goBack,
                          ),
                          Expanded(
                            child: Text(
                              AppStrings.assistantTitle,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: AppStrings.cart,
                            icon: Badge(
                              isLabelVisible: cartCount > 0,
                              backgroundColor: AppColors.orange,
                              textColor: Colors.white,
                              label: Text('$cartCount'),
                              child: Icon(Icons.shopping_cart_outlined,
                                  size: 24, color: ink),
                            ),
                            onPressed: () => context.push(AppRoutes.cart),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),
                  ),
                ),

                // ---------------- Messages ----------------
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: chatState.messages.length + extraRows,
                    itemBuilder: (context, index) {
                      // Extra row at the end: quick buttons or the typing dots
                      if (index == chatState.messages.length) {
                        if (showQuickReplies) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: AppStrings.quickReplies
                                  .map(
                                    (text) => ActionChip(
                                  label: Text(text),
                                  labelStyle: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: ink,
                                  ),
                                  backgroundColor: Colors.white
                                      .withValues(
                                      alpha: dark ? 0.10 : 0.7),
                                  side: BorderSide(
                                    color: AppColors.orange
                                        .withValues(alpha: 0.4),
                                  ),
                                  shape: const StadiumBorder(),
                                  onPressed: () => _send(text),
                                ),
                              )
                                  .toList(),
                            ),
                          );
                        }
                        return const _WaiterRow(child: ChatBubble.typing());
                      }

                      final message = chatState.messages[index];

                      switch (message.card) {
                        case 'menu':
                          return MenuBookCard(onAsk: _askAbout);
                        case 'items':
                          final ids =
                          ((message.orderDraft?['itemIds'] as List?) ?? [])
                              .map((e) => e.toString())
                              .toList();
                          return ItemListCard(itemIds: ids, onAsk: _askAbout);
                        case 'bill':
                        case 'summary':
                          if (index != lastCartCardIndex) {
                            return const SizedBox.shrink();
                          }
                          return BillCard(isFinalBill: message.card == 'bill');
                      }

                      final bubble = ChatBubble(message: message);
                      return message.isFromUser
                          ? bubble
                          : _WaiterRow(child: bubble);
                    },
                  ),
                ),

                // ---------------- View cart ----------------
                if (cartCount > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push(AppRoutes.cart),
                      child: SizedBox(
                        height: 44,
                        child: AppCard(
                          radius: 22,
                          padding: EdgeInsets.zero,
                          borderColor:
                          AppColors.orange.withValues(alpha: 0.5),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shopping_cart_outlined,
                                    size: 18, color: accent),
                                const SizedBox(width: 8),
                                Text(
                                  '${AppStrings.viewCart} ($cartCount items)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // ---------------- Input bar ----------------
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SizedBox(
                      height: 60,
                      child: AppCard(
                        radius: 30,
                        padding: EdgeInsets.zero,
                        child: Row(
                          children: [
                            const SizedBox(width: 18),
                            Expanded(
                              child: TextField(
                                controller: _textController,
                                style: TextStyle(fontSize: 15, color: ink),
                                cursorColor: AppColors.orange,
                                textInputAction: TextInputAction.send,
                                decoration: InputDecoration(
                                  hintText: AppStrings.assistantHint,
                                  hintStyle:
                                  TextStyle(fontSize: 14, color: muted),
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onSubmitted: _send,
                              ),
                            ),
                            const SizedBox(width: 8),
                            MicButton(
                                isListening: _isListening, onTap: _toggleMic),
                            const SizedBox(width: 8),
                            Semantics(
                              button: true,
                              label: 'Send',
                              child: GestureDetector(
                                onTap: () => _send(_textController.text),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.orange,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.orange
                                            .withValues(alpha: 0.35),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.send_rounded,
                                      size: 20, color: Colors.white),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small waiter avatar next to the waiter's messages.
class _WaiterRow extends StatelessWidget {
  final Widget child;

  const _WaiterRow({required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.orange.withValues(alpha: 0.18),
          child: const Icon(
            Icons.room_service_outlined,
            size: 16,
            color: AppColors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(child: child),
      ],
    );
  }
}