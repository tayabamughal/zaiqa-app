import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../models/cart_item_model.dart';
import '../../providers/cart_provider.dart';

const double _kNavHeight = 66;

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;
Color _accent(BuildContext c) =>
    _isDark(c) ? AppColors.orange : AppColors.orangeDeep;

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final count = ref.watch(cartItemCountProvider);
    final notifier = ref.read(cartProvider.notifier);
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: AppBackground(
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 20, 6),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.canPop()
                              ? context.pop()
                              : context.go(AppRoutes.home),
                          child: SizedBox(
                            width: 38,
                            height: 38,
                            child: AppCard(
                              radius: 18,
                              padding: EdgeInsets.zero,
                              child: Center(
                                child: Icon(Icons.arrow_back_ios_new_rounded,
                                    size: 16, color: _ink(context)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          'Cart',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: _ink(context),
                          ),
                        ),
                        const Spacer(),
                        if (cart.isNotEmpty)
                          GestureDetector(
                            onTap: notifier.clear,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Text(
                                'Clear',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: _accent(context),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Items
                  Expanded(
                    child: cart.isEmpty
                        ? const _EmptyCart()
                        : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      children: [
                        for (var i = 0; i < cart.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _CartRow(
                              item: cart[i],
                              onMinus: () => notifier
                                  .decrement(cart[i].menuItem.id),
                              onPlus: () => notifier
                                  .increment(cart[i].menuItem.id),
                              onRemove: () => notifier
                                  .removeItem(cart[i].menuItem.id),
                            )
                                .animate()
                                .fadeIn(
                                delay: (40 * i).ms,
                                duration: 260.ms)
                                .slideY(begin: 0.06),
                          ),
                        AppButton(
                          label: '+ Add more items',
                          outlined: true,
                          onPressed: () => context.go(AppRoutes.home),
                        ),
                      ],
                    ),
                  ),

                  // Total + Checkout
                  if (cart.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: AppCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total · $count ${count == 1 ? 'item' : 'items'}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _sub(context),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    Helpers.formatPrice(total),
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: _ink(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          AppButton(
                            label: 'Checkout',
                            onPressed: () => context.push(AppRoutes.checkout),
                          ),
                        ],
                      ),
                    ),

                  // Space reserved for the floating nav bar
                  SizedBox(height: _kNavHeight + 20 + safeBottom),
                ],
              ),
            ),

            // Floating glass nav bar
            Positioned(
              left: 20,
              right: 20,
              bottom: 4,
              child: SafeArea(
                top: false,
                child: _NavBar(cartCount: count),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------

class _CartRow extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onRemove;

  const _CartRow({
    required this.item,
    required this.onMinus,
    required this.onPlus,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final hasNote = item.note != null && item.note!.trim().isNotEmpty;

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _Thumb(url: item.menuItem.imageUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.menuItem.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _ink(context),
                  ),
                ),
                if (hasNote)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      item.note!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontStyle: FontStyle.italic,
                        color: _sub(context),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  Helpers.formatPrice(item.subtotal),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _accent(context),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _QtyButton(icon: Icons.remove, onTap: onMinus),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '${item.quantity}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _ink(context),
                      ),
                    ),
                  ),
                  _QtyButton(icon: Icons.add, onTap: onPlus, filled: true),
                ],
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: onRemove,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    'Remove',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _accent(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final String url;
  const _Thumb({required this.url});

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
      color: AppColors.orange.withValues(alpha: 0.14),
      child: Icon(Icons.lunch_dining_rounded,
          size: 28, color: AppColors.orange.withValues(alpha: 0.7)),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 60,
        height: 60,
        child: url.isEmpty
            ? fallback()
            : Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback(),
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _QtyButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: filled
              ? AppColors.orange
              : (dark
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.white.withValues(alpha: 0.85)),
          shape: BoxShape.circle,
          border: filled
              ? null
              : Border.all(color: AppColors.orange.withValues(alpha: 0.35)),
        ),
        child: Icon(icon,
            size: 16, color: filled ? Colors.white : _accent(context)),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shopping_bag_outlined,
                size: 40, color: AppColors.orange),
          ),
          const SizedBox(height: 16),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _ink(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add something tasty from the menu.',
            style: TextStyle(color: _sub(context)),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 180,
            child: AppButton(
              label: 'Browse menu',
              onPressed: () => context.go(AppRoutes.home),
            ),
          ),
        ],
      ),
    );
  }
}

/// Glass nav bar with "Cart" active.
class _NavBar extends StatelessWidget {
  final int cartCount;
  const _NavBar({required this.cartCount});

  static const _idle = [
    Icons.home_outlined,
    Icons.shopping_bag_outlined,
    Icons.receipt_long_outlined,
    Icons.person_outline_rounded,
  ];
  static const _active = [
    Icons.home_rounded,
    Icons.shopping_bag_rounded,
    Icons.receipt_long_rounded,
    Icons.person_rounded,
  ];
  static const _labels = ['Home', 'Cart', 'Orders', 'Profile'];
  static const int _current = 1;

  void _go(BuildContext context, int i) {
    switch (i) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 2:
        context.push(AppRoutes.myOrders);
        break;
      case 3:
        context.push(AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inactive = _sub(context);
    return SizedBox(
      height: _kNavHeight,
      child: AppCard(
        radius: 32,
        padding: EdgeInsets.zero,
        child: Row(
          children: List.generate(4, (i) {
            final on = i == _current;
            final color = on ? AppColors.orange : inactive;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _go(context, i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Badge(
                      isLabelVisible: i == 1 && cartCount > 0,
                      backgroundColor: AppColors.orange,
                      textColor: Colors.white,
                      label: Text('$cartCount'),
                      child: Icon(on ? _active[i] : _idle[i],
                          color: color, size: 25),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _labels[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}