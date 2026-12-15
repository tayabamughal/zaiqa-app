import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/admin_glass.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';

class LiveOrdersScreen extends ConsumerWidget {
  const LiveOrdersScreen({super.key});

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    await ref.read(authControllerProvider.notifier).logout();
    if (context.mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveOrdersAsync = ref.watch(liveOrdersProvider);
    final dark = adminIsDark(context);
    final ink = adminInk(context);
    final safeBottom = MediaQuery.of(context).padding.bottom;

    final orders = liveOrdersAsync.valueOrNull ?? <OrderModel>[];
    int count(String s) => orders.where((o) => o.status == s).length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: AdminBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    AdminHeader(
                      title: AppStrings.liveOrders,
                      showBack: false,
                      trailing: IconButton(
                        tooltip: AppStrings.logout,
                        icon: Icon(Icons.logout_rounded,
                            size: 22, color: ink),
                        onPressed: () => _handleLogout(context, ref),
                      ),
                    ),

                    // ---------------- Stats ----------------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'New',
                              value: count('received'),
                              color: AppColors.orange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatTile(
                              label: 'Preparing',
                              value: count('preparing'),
                              color: const Color(0xFFF2B705),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatTile(
                              label: 'Ready',
                              value: count('ready'),
                              color: const Color(0xFF2E9E5B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ---------------- Orders ----------------
                    Expanded(
                      child: liveOrdersAsync.when(
                        data: (orders) {
                          if (orders.isEmpty) {
                            return Center(
                              child: Padding(
                                padding:
                                const EdgeInsets.fromLTRB(32, 0, 32, 80),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 84,
                                      height: 84,
                                      decoration: BoxDecoration(
                                        color: AppColors.orange
                                            .withValues(alpha: 0.14),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.inbox_outlined,
                                          size: 38, color: AppColors.orange),
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      'No live orders right now',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'New orders will appear here automatically.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: adminMuted(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          return ListView.separated(
                            padding: EdgeInsets.fromLTRB(
                                16, 12, 16, 66 + 4 + 20 + safeBottom),
                            itemCount: orders.length,
                            separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                            itemBuilder: (context, index) =>
                                _LiveOrderCard(order: orders[index]),
                          );
                        },
                        loading: () => const LoadingView(),
                        error: (e, _) => ErrorView(message: e.toString()),
                      ),
                    ),
                  ],
                ),

                // ---------------- Floating admin nav ----------------
                const Positioned(
                  left: 16,
                  right: 16,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: _AdminNav(),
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

class _StatTile extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: adminInk(context),
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: adminMuted(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Orders (current) / Menu / Categories / Settings
class _AdminNav extends StatelessWidget {
  const _AdminNav();

  static const _items = <(IconData, IconData, String, String)>[
    (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Orders',
    AppRoutes.adminLiveOrders),
    (Icons.restaurant_menu_rounded, Icons.restaurant_menu_outlined, 'Menu',
    AppRoutes.adminMenu),
    (Icons.category_rounded, Icons.category_outlined, 'Categories',
    AppRoutes.adminCategories),
    (Icons.settings_rounded, Icons.settings_outlined, 'Settings',
    AppRoutes.adminSettings),
  ];

  @override
  Widget build(BuildContext context) {
    final inactive = adminMuted(context);

    return SizedBox(
      height: 66,
      child: AdminCard(
        radius: 32,
        child: Row(
          children: List.generate(_items.length, (i) {
            final item = _items[i];
            final on = i == 0;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (!on) context.push(item.$4);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(on ? item.$1 : item.$2,
                        size: 25, color: on ? AppColors.orange : inactive),
                    const SizedBox(height: 3),
                    Text(
                      item.$3,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                        color: on ? AppColors.orange : inactive,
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

class _LiveOrderCard extends ConsumerWidget {
  final OrderModel order;

  const _LiveOrderCard({required this.order});

  String _ago(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return Helpers.formatDate(time);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = adminInk(context);
    final muted = adminMuted(context);
    final accent = adminAccent(context);
    final isReceived = order.status == 'received';
    final shortId = (order.id.length >= 6 ? order.id.substring(0, 6) : order.id)
        .toUpperCase();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/admin/orders/${order.id}'),
      child: AdminCard(
        radius: 22,
        borderColor: isReceived ? AppColors.orange : null,
        borderWidth: isReceived ? 1.5 : 1,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: '#$shortId',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                      children: [
                        TextSpan(
                          text: '  ${order.userName}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _StatusPill(status: order.status),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              _ago(order.createdAt),
              style: TextStyle(fontSize: 12, color: muted),
            ),
            const SizedBox(height: 8),
            ...order.items.map(
                  (item) => Text(
                '${item.quantity}x ${item.name}',
                style: TextStyle(color: ink, fontSize: 13.5, height: 1.4),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Helpers.formatPrice(order.total),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () {
                      final nextStatus = isReceived ? 'preparing' : 'ready';
                      ref
                          .read(orderControllerProvider.notifier)
                          .updateStatus(order.id, nextStatus);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(isReceived ? 'Start preparing' : 'Mark ready'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final dark = adminIsDark(context);
    Color bg;
    Color fg;
    switch (status) {
      case 'received':
        bg = AppColors.orange.withValues(alpha: 0.18);
        fg = dark ? const Color(0xFFFFB27A) : const Color(0xFF8F3306);
        break;
      case 'preparing':
        bg = const Color(0xFFF2B705).withValues(alpha: 0.22);
        fg = dark ? const Color(0xFFFFD866) : const Color(0xFF6B4E00);
        break;
      case 'ready':
        bg = const Color(0xFF2E7D32).withValues(alpha: 0.18);
        fg = dark ? const Color(0xFF9BE3A0) : const Color(0xFF14532D);
        break;
      default:
        bg = Colors.grey.withValues(alpha: 0.2);
        fg = dark ? Colors.white70 : const Color(0xFF444444);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        Helpers.orderStatusLabel(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}