import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/admin_glass.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../core/constants/app_colors.dart';
class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  static const _statusFlow = ['received', 'preparing', 'ready', 'delivered'];

  String _nextLabel(String status) {
    switch (status) {
      case 'preparing':
        return 'Start preparing';
      case 'ready':
        return 'Mark as ready';
      case 'delivered':
        return 'Mark as delivered';
      default:
        return 'Mark as ${Helpers.orderStatusLabel(status)}';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderByIdProvider(orderId));

    final title = orderAsync.maybeWhen(
      data: (o) =>
      'Order #${(o.id.length >= 6 ? o.id.substring(0, 6) : o.id).toUpperCase()}',
      orElse: () => 'Order Detail',
    );

    return AdminBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              AdminHeader(title: title),
              Expanded(
                child: orderAsync.when(
                  data: (order) => _buildBody(context, ref, order),
                  loading: () => const LoadingView(),
                  error: (e, _) => ErrorView(message: e.toString()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, OrderModel order) {
    final currentIndex = _statusFlow.indexOf(order.status);
    final nextStatus =
    currentIndex >= 0 && currentIndex < _statusFlow.length - 1
        ? _statusFlow[currentIndex + 1]
        : null;
    final ink = adminInk(context);
    final muted = adminMuted(context);
    final canChange = order.status != 'cancelled' && order.status != 'delivered';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        // ---- Progress ----
        if (order.status == 'cancelled')
          AdminCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.cancel_outlined, color: adminDanger(context)),
                const SizedBox(width: 10),
                Text(
                  'This order was cancelled',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: adminDanger(context),
                  ),
                ),
              ],
            ),
          )
        else
          AdminCard(
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 14),
            child: Row(
              children: [
                for (var i = 0; i < _statusFlow.length; i++)
                  Expanded(
                    child: _ProgressStep(
                      label: Helpers.orderStatusLabel(_statusFlow[i]),
                      index: i,
                      count: _statusFlow.length,
                      currentIndex: currentIndex,
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 14),

        // ---- Customer ----
        AdminCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(
                icon: Icons.person_outline,
                child: Text(
                  order.userName,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.phone_outlined,
                child: Text(order.userPhone,
                    style: TextStyle(fontSize: 14.5, color: ink)),
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.location_on_outlined,
                child: Text(order.address,
                    style: TextStyle(fontSize: 14.5, height: 1.35, color: ink)),
              ),
              const SizedBox(height: 12),
              Text(
                Helpers.formatDate(order.createdAt),
                style: TextStyle(fontSize: 12, color: muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ---- Items ----
        AdminCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            children: [
              for (final item in order.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.quantity} x ${item.name}',
                              style: TextStyle(fontSize: 14.5, color: ink),
                            ),
                          ),
                          Text(
                            Helpers.formatPrice(item.subtotal),
                            style: TextStyle(fontSize: 14.5, color: ink),
                          ),
                        ],
                      ),
                      if (item.note != null && item.note!.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              item.note!,
                              style: TextStyle(
                                fontSize: 12,
                                color: adminAccent(context),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Divider(height: 1, color: muted.withValues(alpha: 0.3)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  Text(
                    Helpers.formatPrice(order.total),
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: adminAccent(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ---- Actions ----
        if (canChange) ...[
          const SizedBox(height: 22),
          if (nextStatus != null)
            AdminButton(
              label: _nextLabel(nextStatus),
              onPressed: () => ref
                  .read(orderControllerProvider.notifier)
                  .updateStatus(order.id, nextStatus),
            ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () => ref
                  .read(orderControllerProvider.notifier)
                  .cancelOrder(order.id),
              child: Text(
                'Cancel order',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: adminDanger(context),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Widget child;
  const _InfoRow({required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.orange.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: AppColors.orange),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// One dot of the horizontal progress line, with its label under it.
class _ProgressStep extends StatelessWidget {
  final String label;
  final int index;
  final int count;
  final int currentIndex;

  const _ProgressStep({
    required this.label,
    required this.index,
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final done = index <= currentIndex;
    final idle = adminMuted(context).withValues(alpha: 0.35);
    final leftOn = index <= currentIndex;
    final rightOn = index < currentIndex;

    return Column(
      children: [
        SizedBox(
          height: 18,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 3,
                  color: index == 0
                      ? Colors.transparent
                      : (leftOn ? AppColors.orangeDeep : idle),
                ),
              ),
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: done ? AppColors.orangeDeep : idle,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Container(
                  height: 3,
                  color: index == count - 1
                      ? Colors.transparent
                      : (rightOn ? AppColors.orangeDeep : idle),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: done ? FontWeight.w700 : FontWeight.w500,
            color: done ? adminInk(context) : adminMuted(context),
          ),
        ),
      ],
    );
  }
}