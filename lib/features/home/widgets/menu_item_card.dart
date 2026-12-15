import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/helpers.dart';
import '../../../models/menu_item_model.dart';
import '../../../providers/cart_provider.dart';

class MenuItemCard extends ConsumerWidget {
  final MenuItemModel item;

  const MenuItemCard({super.key, required this.item});

  String _tagLabel(String tag) =>
      tag.isEmpty ? '' : tag[0].toUpperCase() + tag.substring(1);

  Widget _placeholder(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF3A2E28), Color(0xFF2A211D)]
              : const [AppColors.orangeTint, Color(0xFFFFD9BD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.lunch_dining_rounded,
          size: 42,
          color: AppColors.orange.withValues(alpha: 0.55),
        ),
      ),
    );
  }

  Widget _image(bool isDark) {
    if (item.imageUrl.isEmpty) return _placeholder(isDark);
    return Image.network(
      item.imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) =>
      progress == null ? child : _placeholder(isDark),
      errorBuilder: (context, error, stackTrace) => _placeholder(isDark),
    );
  }

  void _showAddedSnack(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1500),
          content: Text('${item.name} added'),
          action: SnackBarAction(
            label: 'View Cart',
            onPressed: () => context.push(AppRoutes.cart),
          ),
        ),
      );
  }

  Widget _actionButton(BuildContext context, WidgetRef ref, int qty) {
    if (!item.isAvailable) return const SizedBox.shrink();

    if (qty == 0) {
      return GestureDetector(
        onTap: () {
          ref.read(cartProvider.notifier).addItem(item);
          _showAddedSnack(context);
        },
        child: Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: AppColors.orange,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
        ),
      );
    }

    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.orange,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            onTap: () => ref.read(cartProvider.notifier).decrement(item.id),
          ),
          Text(
            '$qty',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            onTap: () => ref.read(cartProvider.notifier).increment(item.id),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final qty = ref.watch(
      cartProvider.select(
            (cart) => cart
            .where((c) => c.menuItem.id == item.id)
            .fold<int>(0, (sum, c) => sum + c.quantity),
      ),
    );

    return GestureDetector(
      onTap: () => context.push('/item/${item.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _image(isDark),
                      if (item.tags.isNotEmpty && item.tags.first.isNotEmpty)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.93),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _tagLabel(item.tags.first),
                              style: const TextStyle(
                                color: AppColors.orange,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      if (!item.isAvailable)
                        Positioned.fill(
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.45),
                            alignment: Alignment.center,
                            child: const Text(
                              'Sold out',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Helpers.formatPrice(item.price),
                            style: const TextStyle(
                              color: AppColors.orange,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _actionButton(context, ref, qty),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 26,
        height: 34,
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}