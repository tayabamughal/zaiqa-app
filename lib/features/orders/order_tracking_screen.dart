import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;
Color _accent(BuildContext c) =>
    _isDark(c) ? AppColors.orange : AppColors.orangeDeep;

class OrderTrackingScreen extends ConsumerWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  // Timeline shown to the customer (5 steps).
  // The database has 4 statuses, so they are mapped onto these steps.
  static const _steps = <({String title, String subtitle})>[
    (title: 'Order placed', subtitle: 'We have received your order'),
    (title: 'Confirmed', subtitle: 'Restaurant accepted your order'),
    (title: 'Preparing', subtitle: 'Your food is being prepared'),
    (title: 'Out for delivery', subtitle: 'Your order is on its way'),
    (title: 'Delivered', subtitle: 'Enjoy your meal'),
  ];

  /// status -> index of the current step
  static int _activeIndex(String status) {
    switch (status) {
      case 'received':
        return 0;
      case 'preparing':
        return 2;
      case 'ready':
        return 3;
      case 'delivered':
        return 4;
      default:
        return 0;
    }
  }

  /// Big text in the top card for finished orders (delivered / cancelled).
  static String _headline(String status) {
    switch (status) {
      case 'received':
        return 'Waiting for confirmation';
      case 'preparing':
        return 'Being prepared';
      case 'ready':
        return 'On its way';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  /// Estimated arrival text (derived from the current status).
  static String _eta(String status) {
    switch (status) {
      case 'received':
        return '30–40 min';
      case 'preparing':
        return '20–25 min';
      case 'ready':
        return '5–10 min';
      default:
        return _headline(status);
    }
  }

  static String _statusLabel(String s) {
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

  static Color _statusColor(String s) {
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

  /// e.g. 7:45 pm
  static String _formatTime(DateTime d) {
    final l = d.toLocal();
    final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
    final m = l.minute.toString().padLeft(2, '0');
    final p = l.hour >= 12 ? 'pm' : 'am';
    return '$h:$m $p';
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel order?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, cancel',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(orderControllerProvider.notifier).cancelOrder(orderId);
    }
  }

  void _showHelp(BuildContext context, OrderModel order) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Need help?'),
        content: Text(
          'Please contact the restaurant and mention your order '
              '#${_shortId(order.id)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderByIdProvider(orderId));

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.canPop()
                          ? context.pop()
                          : context.go(AppRoutes.myOrders),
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
                      'Track order',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _ink(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: orderAsync.when(
                  loading: () => const LoadingView(),
                  error: (e, _) => ErrorView(
                    message: 'Could not load this order.',
                    onRetry: () =>
                        ref.invalidate(orderByIdProvider(orderId)),
                  ),
                  data: (order) => _buildBody(context, ref, order),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, OrderModel order) {
    final cancelled = order.status == 'cancelled';
    final delivered = order.status == 'delivered';
    final finished = cancelled || delivered;
    final active = _activeIndex(order.status);
    final color = _statusColor(order.status);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top card: order id, status chip, estimated arrival
                SizedBox(
                  width: double.infinity,
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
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
                        const SizedBox(height: 10),
                        Text(
                          finished
                              ? Helpers.formatDate(order.createdAt)
                              : 'Estimated arrival',
                          style: TextStyle(fontSize: 12, color: _sub(context)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _eta(order.status),
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: cancelled ? color : _accent(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Timeline (hidden for cancelled orders)
                if (!cancelled)
                  SizedBox(
                    width: double.infinity,
                    child: AppCard(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
                      child: Column(
                        children: [
                          for (var i = 0; i < _steps.length; i++)
                            _TimelineRow(
                              title: _steps[i].title,
                              subtitle: i == 0
                                  ? _formatTime(order.createdAt)
                                  : (i == 3 && i > active && !delivered)
                                  ? 'Waiting for the kitchen'
                                  : _steps[i].subtitle,
                              done: i < active || delivered,
                              current: i == active && !delivered,
                              isLast: i == _steps.length - 1,
                            ),
                        ],
                      ),
                    ),
                  ),
                if (!cancelled) const SizedBox(height: 14),

                // Delivering to
                SizedBox(
                  width: double.infinity,
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          title: 'Delivering to',
                          text: order.address,
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.payments_outlined,
                          text:
                          'Cash on delivery · ${Helpers.formatPrice(order.total)}',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Actions (pinned to the bottom)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            children: [
              if (order.status == 'received') ...[
                AppButton(
                  label: 'Cancel order',
                  outlined: true,
                  onPressed: () => _confirmCancel(context, ref),
                ),
                const SizedBox(height: 10),
              ],
              AppButton(
                label: 'Need help?',
                outlined: true,
                onPressed: () => _showHelp(context, order),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _shortId(String id) =>
    (id.length <= 6 ? id : id.substring(0, 6)).toUpperCase();

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------

class _TimelineRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool done;
  final bool current;
  final bool isLast;

  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.current,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    final reached = done || current;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: done
                      ? AppColors.orange
                      : (dark ? AppColors.darkCard : Colors.white),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: reached
                        ? AppColors.orange
                        : AppColors.orange.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  boxShadow: current
                      ? [
                    BoxShadow(
                      color: AppColors.orange.withValues(alpha: 0.45),
                      blurRadius: 10,
                    ),
                  ]
                      : null,
                ),
                child: done
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : current
                    ? Center(
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: done
                        ? AppColors.orange
                        : AppColors.orange.withValues(alpha: 0.22),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: current ? FontWeight.w800 : FontWeight.w600,
                      color: reached
                          ? _ink(context)
                          : _ink(context).withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: reached
                          ? _sub(context)
                          : _sub(context).withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String text;

  const _InfoRow({required this.icon, required this.text, this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.orange),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: TextStyle(fontSize: 11.5, color: _sub(context)),
                ),
              Text(
                text,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _ink(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}