import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../models/menu_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/menu_provider.dart';

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;

/// Prep time as a range ("15–20 min"). Returns null when admin has not set it.
String? _timeLabel(int minutes) =>
    minutes <= 0 ? null : '$minutes–${minutes + 5} min';

/// A rating only counts when it is above zero (set from real reviews / admin).
bool _hasRating(MenuItemModel item) => item.rating > 0;

// ---------------------------------------------------------------------------
// Special instructions: the chips depend on what kind of item it is,
// so a cold drink never shows "No onions" and a burger never shows "No ice".
// ---------------------------------------------------------------------------

const _generalNotes = [
  'Pack separately',
  'Deliver fast',
  'Call on arrival',
];

const _drinkNotes = [
  'Extra cold',
  'Less ice',
  'No ice',
  'No straw',
];

const _foodNotes = [
  'Extra spicy',
  'Less spicy',
  'No onions',
  'Less oil',
  'Extra sauce',
  'No cutlery',
];

const _pizzaNotes = [
  'Extra cheese',
  'Well done',
  'Cut in more slices',
  'Extra spicy',
  'Extra sauce',
  'No olives',
];

const _burgerNotes = [
  'Extra spicy',
  'No onions',
  'No mayo',
  'Extra sauce',
  'Extra crispy',
  'Less oil',
];

const _snackNotes = [
  'Extra crispy',
  'Extra salt',
  'Less salt',
  'Extra ketchup',
];

const _desiNotes = [
  'Extra spicy',
  'Less spicy',
  'Less oil',
  'Extra gravy',
  'No green chilies',
];

const _dessertNotes = [
  'Less sweet',
  'Serve cold',
  'Extra topping',
];

final _drinkWords = RegExp(
    r'\b(cola|coke|pepsi|sprite|fanta|7up|mirinda|soda|drink|drinks|juice|shake|milkshake|water|tea|chai|coffee|latte|lassi|lemonade|mojito|smoothie|bottle|can|beverage)\b');
final _pizzaWords = RegExp(r'\b(pizza)\b');
final _burgerWords =
RegExp(r'\b(burger|burgers|shawarma|wrap|roll|rolls|sandwich|zinger)\b');
final _snackWords = RegExp(r'\b(fries|nuggets|wings|snack|snacks|samosa)\b');
final _desiWords = RegExp(
    r'\b(karahi|biryani|pulao|salan|curry|handi|roti|naan|tikka|bbq)\b');
final _dessertWords =
RegExp(r'\b(dessert|cake|ice cream|kulfi|brownie|sweet|pudding)\b');

/// Returns the instruction chips that make sense for this item.
/// Only the name and tags are checked (not the description).
List<String> _notesFor(MenuItemModel item) {
  final text = '${item.name} ${item.tags.join(' ')}'.toLowerCase();

  if (_dessertWords.hasMatch(text)) {
    return {..._dessertNotes, ..._generalNotes}.toList();
  }
  if (_drinkWords.hasMatch(text)) {
    return {..._drinkNotes, ..._generalNotes}.toList();
  }
  if (_pizzaWords.hasMatch(text)) {
    return {..._pizzaNotes, ..._generalNotes}.toList();
  }
  if (_burgerWords.hasMatch(text)) {
    return {..._burgerNotes, ..._generalNotes}.toList();
  }
  if (_snackWords.hasMatch(text)) {
    return {..._snackNotes, ..._generalNotes}.toList();
  }
  if (_desiWords.hasMatch(text)) {
    return {..._desiNotes, ..._generalNotes}.toList();
  }
  return {..._foodNotes, ..._generalNotes}.toList();
}

class ItemDetailScreen extends ConsumerStatefulWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  int _quantity = 1;
  bool _expanded = false;
  final Set<String> _quick = {};
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  String? _buildNote() {
    final parts = <String>[
      ..._quick,
      if (_noteController.text.trim().isNotEmpty) _noteController.text.trim(),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  void _addToCart(MenuItemModel item) {
    HapticFeedback.lightImpact();
    ref.read(cartProvider.notifier).addItem(
      item,
      quantity: _quantity,
      note: _buildNote(),
    );
    final messenger = ScaffoldMessenger.of(context);
    final dark = _isDark(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? AppColors.darkCard : AppColors.brown,
        duration: const Duration(milliseconds: 1500),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          '$_quantity x ${item.name} added to cart',
          style: const TextStyle(color: AppColors.darkText),
        ),
      ),
    );
    _goBack();
  }

  @override
  Widget build(BuildContext context) {
    final item = ref.watch(menuItemByIdProvider(widget.itemId));
    final cartCount = ref.watch(cartItemCountProvider);
    final dark = _isDark(context);
    final ink = _ink(context);
    final sub = _sub(context);
    final topInset = MediaQuery.of(context).padding.top;

    Widget glassButton({
      required IconData icon,
      required VoidCallback onTap,
      int badge = 0,
    }) {
      return GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: AppCard(
            radius: 21,
            padding: EdgeInsets.zero,
            child: Center(
              child: Badge(
                isLabelVisible: badge > 0,
                backgroundColor: AppColors.orange,
                textColor: Colors.white,
                label: Text('$badge'),
                child: Icon(icon, size: 19, color: ink),
              ),
            ),
          ),
        ),
      );
    }

    final topButtons = Positioned(
      top: topInset + 10,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          glassButton(
              icon: Icons.arrow_back_ios_new_rounded, onTap: _goBack),
          glassButton(
            icon: Icons.shopping_bag_outlined,
            badge: cartCount,
            onTap: () => context.push(AppRoutes.cart),
          ),
        ],
      ),
    );

    if (item == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off_rounded,
                        size: 56, color: AppColors.orange.withValues(alpha: 0.7)),
                    const SizedBox(height: 12),
                    Text(
                      'Item not found',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'This dish may have been removed.',
                      style: TextStyle(fontSize: 13.5, color: sub),
                    ),
                  ],
                ),
              ),
              topButtons,
            ],
          ),
        ),
      );
    }

    Widget imageFallback() => Container(
      color: AppColors.orange.withValues(alpha: 0.14),
      child: Icon(Icons.lunch_dining_rounded,
          size: 90, color: AppColors.orange.withValues(alpha: 0.7)),
    );

    // More items from the same category
    final related = (ref.watch(menuItemsProvider).valueOrNull ??
        <MenuItemModel>[])
        .where((m) =>
    m.id != item.id &&
        m.categoryId == item.categoryId &&
        m.isAvailable)
        .take(8)
        .toList();

    final longDescription = item.description.length > 120;

    final hasRating = _hasRating(item);
    final timeLabel = _timeLabel(item.prepMinutes);
    final notes = _notesFor(item);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: _BottomBar(
          available: item.isAvailable,
          quantity: _quantity,
          total: Helpers.formatPrice(item.price * _quantity),
          onMinus: () {
            if (_quantity > 1) setState(() => _quantity--);
          },
          onPlus: () {
            if (_quantity < 20) setState(() => _quantity++);
          },
          onAdd: () => _addToCart(item),
        ),
        body: AppBackground(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Hero image
                  SizedBox(
                    height: 300 + topInset,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        item.imageUrl.isNotEmpty
                            ? Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (c, child, p) =>
                          p == null ? child : imageFallback(),
                          errorBuilder: (_, __, ___) => imageFallback(),
                        )
                            : imageFallback(),
                        // Soft shade so the top buttons stay visible
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.center,
                              colors: [Color(0x66000000), Color(0x00000000)],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Content sheet (overlaps the image)
                  Transform.translate(
                    offset: const Offset(0, -26),
                    child: Container(
                      decoration: BoxDecoration(
                        color: dark
                            ? AppColors.darkBg
                            : AppColors.gradientTop,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(28)),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name + price
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: TextStyle(
                                    fontSize: 24,
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                    color: ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                Helpers.formatPrice(item.price),
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.orange,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Stars (only when a real rating exists) + availability
                          Row(
                            children: [
                              if (hasRating) ...[
                                ...List.generate(5, (i) {
                                  final filled = i < item.rating.round();
                                  return Icon(
                                    filled
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 18,
                                    color: const Color(0xFFFFB300),
                                  );
                                }),
                                const SizedBox(width: 6),
                                Text(
                                  item.rating.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                              ] else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.orange
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'New',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.orange,
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (item.isAvailable
                                      ? const Color(0xFF2E9E5B)
                                      : const Color(0xFFD64545))
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  item.isAvailable
                                      ? 'Available'
                                      : 'Unavailable',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: item.isAvailable
                                        ? const Color(0xFF2E9E5B)
                                        : const Color(0xFFD64545),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (item.tags.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: item.tags
                                  .map(
                                    (tag) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.orange.withValues(
                                        alpha: dark ? 0.18 : 0.12),
                                    borderRadius:
                                    BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    tag,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: dark
                                          ? AppColors.orange
                                          : AppColors.accentText,
                                    ),
                                  ),
                                ),
                              )
                                  .toList(),
                            ),
                          ],

                          const SizedBox(height: 18),

                          // Info tiles: only real data is shown
                          Row(
                            children: [
                              Expanded(
                                child: _InfoTile(
                                  icon: Icons.star_rounded,
                                  label: 'Rating',
                                  value: hasRating
                                      ? item.rating.toStringAsFixed(1)
                                      : 'New',
                                ),
                              ),
                              if (timeLabel != null) ...[
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _InfoTile(
                                    icon: Icons.schedule_rounded,
                                    label: 'Ready in',
                                    value: timeLabel,
                                  ),
                                ),
                              ],
                              const SizedBox(width: 10),
                              Expanded(
                                child: _InfoTile(
                                  icon: Icons.payments_outlined,
                                  label: 'Price',
                                  value: Helpers.formatPrice(item.price),
                                ),
                              ),
                            ],
                          ),

                          // Description
                          if (item.description.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            Text(
                              'About this dish',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.description,
                              maxLines: _expanded ? null : 3,
                              overflow: _expanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: sub,
                              ),
                            ),
                            if (longDescription)
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _expanded = !_expanded),
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    _expanded ? 'Show less' : 'Read more',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.orange,
                                    ),
                                  ),
                                ),
                              ),
                          ],

                          // Special instructions (chips depend on the item type)
                          if (item.isAvailable) ...[
                            const SizedBox(height: 22),
                            Text(
                              'Special instructions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: notes.map((n) {
                                final on = _quick.contains(n);
                                return GestureDetector(
                                  onTap: () => setState(() {
                                    on ? _quick.remove(n) : _quick.add(n);
                                  }),
                                  child: AnimatedContainer(
                                    duration:
                                    const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: on
                                          ? AppColors.orange
                                          : Colors.white.withValues(
                                          alpha: dark ? 0.08 : 0.7),
                                      borderRadius:
                                      BorderRadius.circular(16),
                                      border: Border.all(
                                        color: on
                                            ? AppColors.orange
                                            : Colors.white.withValues(
                                            alpha: dark ? 0.16 : 0.9),
                                      ),
                                    ),
                                    child: Text(
                                      n,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: on ? Colors.white : ink,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _noteController,
                              maxLines: 2,
                              cursorColor: AppColors.orange,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: ink,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Anything else we should know?',
                                hintStyle:
                                TextStyle(fontSize: 14, color: sub),
                                filled: true,
                                fillColor: Colors.white
                                    .withValues(alpha: dark ? 0.08 : 0.7),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 14),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Colors.white.withValues(
                                        alpha: dark ? 0.16 : 0.9),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                      color: AppColors.orange, width: 1.6),
                                ),
                              ),
                            ),
                          ],

                          // You may also like
                          if (related.isNotEmpty) ...[
                            const SizedBox(height: 26),
                            Text(
                              'You may also like',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (related.isNotEmpty)
                    Transform.translate(
                      offset: const Offset(0, -26),
                      child: Container(
                        color:
                        dark ? AppColors.darkBg : AppColors.gradientTop,
                        padding: const EdgeInsets.only(bottom: 20),
                        child: SizedBox(
                          height: 196,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: related.length,
                            separatorBuilder: (_, __) =>
                            const SizedBox(width: 12),
                            itemBuilder: (context, i) =>
                                _RelatedCard(item: related[i]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              topButtons,
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.orange),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: _ink(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: _sub(context)),
          ),
        ],
      ),
    );
  }
}

class _RelatedCard extends ConsumerWidget {
  final MenuItemModel item;
  const _RelatedCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = _isDark(context);
    final placeholder = Container(
      color: AppColors.orange.withValues(alpha: 0.12),
      child: Icon(Icons.lunch_dining_rounded,
          size: 34, color: AppColors.orange.withValues(alpha: 0.6)),
    );

    return GestureDetector(
      onTap: () => context.push('/item/${item.id}'),
      child: SizedBox(
        width: 150,
        child: Container(
          decoration: BoxDecoration(
            color: dark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: dark ? AppColors.darkBorder : AppColors.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 100,
                width: double.infinity,
                child: item.imageUrl.isEmpty
                    ? placeholder
                    : Image.network(
                  item.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => placeholder,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _ink(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Helpers.formatPrice(item.price),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        ref.read(cartProvider.notifier).addItem(item);
                        final m = ScaffoldMessenger.of(context);
                        m.clearSnackBars();
                        m.showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            backgroundColor:
                            dark ? AppColors.darkCard : AppColors.brown,
                            duration: const Duration(milliseconds: 1200),
                            margin:
                            const EdgeInsets.fromLTRB(20, 0, 20, 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            content: Text(
                              '${item.name} added to cart',
                              style: const TextStyle(
                                  color: AppColors.darkText),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.add_rounded,
                            size: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sticky bottom bar: quantity stepper + Add to cart button.
class _BottomBar extends StatelessWidget {
  final bool available;
  final int quantity;
  final String total;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final VoidCallback onAdd;

  const _BottomBar({
    required this.available,
    required this.quantity,
    required this.total,
    required this.onMinus,
    required this.onPlus,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    final ink = _ink(context);

    Widget stepButton(IconData icon, VoidCallback onTap) => GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 40,
        height: 54,
        child: Icon(icon, size: 20, color: AppColors.orange),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: dark ? AppColors.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(
          top: BorderSide(
              color: dark ? AppColors.darkBorder : AppColors.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              if (available) ...[
                Container(
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: dark ? AppColors.darkBorder : AppColors.border,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      stepButton(Icons.remove_rounded, onMinus),
                      SizedBox(
                        width: 26,
                        child: Text(
                          '$quantity',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                      ),
                      stepButton(Icons.add_rounded, onPlus),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: AppButton(
                  label: available
                      ? '${AppStrings.addToCart} · $total'
                      : 'Currently unavailable',
                  onPressed: available ? onAdd : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}