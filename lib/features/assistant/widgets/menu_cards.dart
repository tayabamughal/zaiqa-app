import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/category_model.dart';
import '../../../models/menu_item_model.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/menu_provider.dart';

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;

/// Called when the customer taps an item to talk to the waiter about it.
typedef AskAboutItem = void Function(MenuItemModel item);

/// The whole menu, shown inside the chat like an open menu card.
class MenuBookCard extends ConsumerStatefulWidget {
  final AskAboutItem onAsk;

  const MenuBookCard({super.key, required this.onAsk});

  @override
  ConsumerState<MenuBookCard> createState() => _MenuBookCardState();
}

class _MenuBookCardState extends ConsumerState<MenuBookCard> {
  String _selectedCategory = '';

  @override
  Widget build(BuildContext context) {
    final muted = _sub(context);

    final itemsAsync = ref.watch(menuItemsProvider);
    final categories = [
      ...(ref.watch(categoriesProvider).valueOrNull ?? <CategoryModel>[]),
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final all = (itemsAsync.valueOrNull ?? <MenuItemModel>[])
        .where((i) => i.isAvailable)
        .toList();
    final shown = _selectedCategory.isEmpty
        ? all
        : all.where((i) => i.categoryId == _selectedCategory).toList();

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              '${AppStrings.appName} Menu',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.orange,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _Pill(
                  label: 'All',
                  selected: _selectedCategory.isEmpty,
                  onTap: () => setState(() => _selectedCategory = ''),
                ),
                ...categories.map(
                      (c) => _Pill(
                    label: c.name,
                    selected: _selectedCategory == c.id,
                    onTap: () => setState(() => _selectedCategory = c.id),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          if (itemsAsync.isLoading && all.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('No items here yet',
                    style: TextStyle(color: muted)),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: shown.length,
                itemBuilder: (context, i) => _ChatItemRow(
                  item: shown[i],
                  onAsk: widget.onAsk,
                  showDivider: i != shown.length - 1,
                ),
              ),
            ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Tap an item to ask the waiter about it',
              style: TextStyle(fontSize: 11.5, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// A few specific items as cards, for example after "show me burgers".
class ItemListCard extends ConsumerWidget {
  final List<String> itemIds;
  final AskAboutItem onAsk;

  const ItemListCard({super.key, required this.itemIds, required this.onAsk});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(menuItemsProvider).valueOrNull ?? <MenuItemModel>[];
    final items = <MenuItemModel>[
      for (final id in itemIds)
        ...all.where((m) => m.id == id && m.isAvailable),
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return _CardShell(
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            _ChatItemRow(
              item: items[i],
              onAsk: onAsk,
              showDivider: i != items.length - 1,
            ),
        ],
      ),
    );
  }
}

/// Glass card that holds the menu inside the chat.
class _CardShell extends StatelessWidget {
  final Widget child;

  const _CardShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          child: AppCard(
            radius: 18,
            padding: const EdgeInsets.all(12),
            borderColor: AppColors.orange.withValues(alpha: 0.4),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.orange
                : AppColors.orange.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : _ink(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatItemRow extends ConsumerWidget {
  final MenuItemModel item;
  final AskAboutItem onAsk;
  final bool showDivider;

  const _ChatItemRow({
    required this.item,
    required this.onAsk,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = _ink(context);
    final muted = _sub(context);

    final placeholder = Container(
      width: 58,
      height: 58,
      color: AppColors.orange.withValues(alpha: 0.12),
      child: Icon(
        Icons.lunch_dining_rounded,
        size: 26,
        color: AppColors.orange.withValues(alpha: 0.6),
      ),
    );

    return InkWell(
      onTap: () => onAsk(item),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
            bottom: BorderSide(color: ink.withValues(alpha: 0.08)),
          )
              : null,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: item.imageUrl.isEmpty
                  ? placeholder
                  : Image.network(
                item.imageUrl,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                loadingBuilder: (c, child, p) =>
                p == null ? child : placeholder,
                errorBuilder: (_, __, ___) => placeholder,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  if (item.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        item.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: muted),
                      ),
                    ),
                  const SizedBox(height: 3),
                  Text(
                    Helpers.formatPrice(item.price),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _AddButton(item: item),
          ],
        ),
      ),
    );
  }
}

/// "+" that turns into a - 1 + stepper once the item is in the cart.
class _AddButton extends ConsumerWidget {
  final MenuItemModel item;

  const _AddButton({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qty = ref.watch(
      cartProvider.select(
            (cart) => cart
            .where((c) => c.menuItem.id == item.id)
            .fold<int>(0, (sum, c) => sum + c.quantity),
      ),
    );
    final cart = ref.read(cartProvider.notifier);

    if (qty == 0) {
      return GestureDetector(
        onTap: () => cart.addItem(item),
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: AppColors.orange,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add, size: 19, color: Colors.white),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.orange,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => cart.decrement(item.id),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.remove, size: 17, color: Colors.white),
            ),
          ),
          Text(
            '$qty',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => cart.addItem(item),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.add, size: 17, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}