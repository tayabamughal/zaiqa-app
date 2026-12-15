import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../providers/cart_provider.dart';

/// Shows the live cart inside the chat.
/// [isFinalBill] = false -> compact running summary (no button)
/// [isFinalBill] = true  -> final bill with the Confirm Order button
/// All numbers come from the cart, never from the AI.
class BillCard extends ConsumerWidget {
  final bool isFinalBill;

  const BillCard({super.key, required this.isFinalBill});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkText : AppColors.brown;
    final sub = dark ? AppColors.darkMuted : AppColors.muted;

    if (cart.isEmpty) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            borderColor: AppColors.orange.withValues(alpha: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.receipt_long,
                        color: AppColors.orange, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      isFinalBill
                          ? AppStrings.yourBill
                          : AppStrings.orderSummary,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final item in cart)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity} x ${item.menuItem.name}',
                            style: TextStyle(fontSize: 14, color: ink),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Helpers.formatPrice(item.subtotal),
                          style: TextStyle(fontSize: 14, color: ink),
                        ),
                      ],
                    ),
                  ),
                Divider(height: 20, color: ink.withValues(alpha: 0.12)),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.total,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                    Text(
                      Helpers.formatPrice(total),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.orange,
                      ),
                    ),
                  ],
                ),
                if (isFinalBill) ...[
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.billNote,
                    style: TextStyle(fontSize: 11.5, height: 1.3, color: sub),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: AppStrings.confirmOrder,
                    onPressed: () => context.push(AppRoutes.checkout),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}