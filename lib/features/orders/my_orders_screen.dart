import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/order_provider.dart';

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;
Color _accent(BuildContext c) =>
    _isDark(c) ? AppColors.orange : AppColors.orangeDeep;

enum _OrderFilter { all, active, delivered, cancelled }

class MyOrdersScreen extends ConsumerStatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  ConsumerState<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends ConsumerState<MyOrdersScreen> {
  _OrderFilter _filter = _OrderFilter.all;

  bool _matches(OrderModel o) {
    switch (_filter) {
      case _OrderFilter.all:
        return true;
      case _OrderFilter.active:
        return o.status == 'received' ||
            o.status == 'preparing' ||
            o.status == 'ready';
      case _OrderFilter.delivered:
        return o.status == 'delivered';
      case _OrderFilter.cancelled:
        return o.status == 'cancelled';
    }
  }

  /// Puts the items of an old order back into the cart.
  /// Prices and availability always come from the live menu.
  Future<void> _reorder(OrderModel order) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final menu = await ref.read(menuItemsProvider.future);
      final before = ref.read(cartItemCountProvider);
      final aiItems = order.items
          .map((e) => (itemId: e.itemId, quantity: e.quantity))
          .toList();
      ref.read(cartProvider.notifier).addFromAiItems(aiItems, menu);
      final added = ref.read(cartItemCountProvider) - before;

      if (!mounted) return;
      if (added <= 0) {
        messenger.showSnackBar(const SnackBar(
          content: Text('These items are not available right now.'),
        ));
        return;
      }
      context.push(AppRoutes.cart);
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(
        content: Text('Could not reorder. Please try again.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(userOrdersProvider);
    final cartCount = ref.watch(cartItemCountProvider);
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: AppBackground(
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
                    child: Text(
                      'My Orders',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: _ink(context),
                      ),
                    ),
                  ),
                  // Filter chips
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        for (final f in _OrderFilter.values)
                          _FilterChip(
                            label: _filterLabel(f),
                            selected: _filter == f,
                            onTap: () => setState(() => _filter = f),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ordersAsync.when(
                      loading: () => const LoadingView(),
                      error: (e, _) => ErrorView(
                        message: 'Could not load your orders.',
                        onRetry: () => ref.invalidate(userOrdersProvider),
                      ),
                      data: (orders) {
                        final list = orders.where(_matches).toList()
                          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

                        if (list.isEmpty) {
                          return _EmptyOrders(filtered: orders.isNotEmpty);
                        }
                        return ListView.separated(
                          padding:
                          EdgeInsets.fromLTRB(20, 8, 20, 100 + safeBottom),
                          itemCount: list.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                          itemBuilder: (context, i) {
                            final o = list[i];
                            return _OrderCard(
                              order: o,
                              onOpen: () => context
                                  .push('${AppRoutes.myOrders}/${o.id}'),
                              onReorder: () => _reorder(o),
                            )
                                .animate()
                                .fadeIn(delay: (40 * i).ms, duration: 280.ms)
                                .slideY(begin: 0.06);
                          },
                        );
                      },
                    ),
                  ),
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
                child: _OrdersNavBar(cartCount: cartCount),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _filterLabel(_OrderFilter f) {
    switch (f) {
      case _OrderFilter.all:
        return 'All';
      case _OrderFilter.active:
        return 'Active';
      case _OrderFilter.delivered:
        return 'Delivered';
      case _OrderFilter.cancelled:
        return 'Cancelled';
    }
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String _shortId(String id) =>
    (id.length <= 6 ? id : id.substring(0, 6)).toUpperCase();

String _statusLabel(String s) {
  switch (s) {
    case 'received':
      return 'Received';
    case 'preparing':
      return 'Preparing';
    case 'ready':
      return 'Ready';
    case 'delivered':
      return 'Delivered';
    case 'cancelled':
      return 'Cancelled';
    default:
      return s;
  }
}

Color _statusColor(String s) {
  switch (s) {
    case 'delivered':
      return const Color(0xFF2E9E5B);
    case 'cancelled':
      return const Color(0xFFD64545);
    case 'ready':
      return const Color(0xFF1C7ED6);
    default:
      return AppColors.orange;
  }
}

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.orange
              : Colors.white.withValues(alpha: dark ? 0.08 : 0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.orange
                : Colors.white.withValues(alpha: dark ? 0.14 : 0.9),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : _ink(context),
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onOpen;
  final VoidCallback onReorder;

  const _OrderCard({
    required this.order,
    required this.onOpen,
    required this.onReorder,
  });

  bool get _isActive =>
      order.status == 'received' ||
          order.status == 'preparing' ||
          order.status == 'ready';

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(order.status);
    final summary =
    order.items.map((e) => '${e.name} x${e.quantity}').join(', ');

    return GestureDetector(
      onTap: onOpen,
      behavior: HitTestBehavior.opaque,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${_shortId(order.id)}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _ink(context),
                    ),
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel(order.status),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              Helpers.formatDate(order.createdAt),
              style: TextStyle(fontSize: 12, color: _sub(context)),
            ),
            const SizedBox(height: 8),
            Text(
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: _sub(context)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  Helpers.formatPrice(order.total),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _ink(context),
                  ),
                ),
                const Spacer(),
                _OutlinePillButton(
                  label: _isActive ? 'Track order' : 'Reorder',
                  onTap: _isActive ? onOpen : onReorder,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlinePillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OutlinePillButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: dark ? 0.06 : 0.55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.orange, width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _accent(context),
          ),
        ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  final bool filtered;
  const _EmptyOrders({required this.filtered});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 72, color: AppColors.orange.withValues(alpha: 0.6)),
          const SizedBox(height: 12),
          Text(
            filtered ? 'No orders in this tab' : 'No orders yet',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _ink(context),
            ),
          ),
          if (!filtered) ...[
            const SizedBox(height: 16),
            _OutlinePillButton(
              label: 'Browse menu',
              onTap: () => context.go(AppRoutes.home),
            ),
          ],
        ],
      ),
    );
  }
}

/// Glass nav bar with "Orders" active.
class _OrdersNavBar extends StatelessWidget {
  final int cartCount;
  const _OrdersNavBar({required this.cartCount});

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
  static const int _current = 2;

  void _go(BuildContext context, int i) {
    switch (i) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.push(AppRoutes.cart);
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
      height: 66,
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