import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../models/cart_item_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;
Color _accent(BuildContext c) =>
    _isDark(c) ? AppColors.orange : AppColors.orangeDeep;
Color _err(BuildContext c) =>
    _isDark(c) ? AppColors.darkError : AppColors.error;

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _prefilled = false;

  // Copy of the cart taken when the order is placed. The cart is cleared
  // right after a successful order, and this stops the summary from
  // flashing empty during that moment.
  List<CartItemModel>? _snapshot;
  double? _snapshotTotal;

  @override
  void dispose() {
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _prefill(dynamic user) {
    if (_prefilled || user == null) return;
    _phoneController.text = (user.phone ?? '').toString();
    _addressController.text = (user.address ?? '').toString();
    _prefilled = true;
  }

  Future<void> _placeOrder() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(currentUserProvider).value;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in again.')),
      );
      return;
    }

    setState(() {
      _snapshot = List.of(ref.read(cartProvider));
      _snapshotTotal = ref.read(cartTotalProvider);
    });

    final orderId =
    await ref.read(orderControllerProvider.notifier).placeOrder(
      userId: user.uid,
      userName: user.name,
      userPhone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
    );

    if (!mounted) return;

    if (orderId == null) {
      final error = ref.read(orderControllerProvider).error;
      setState(() {
        _snapshot = null;
        _snapshotTotal = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              error?.toString() ?? 'Something went wrong. Please try again.'),
        ),
      );
      return;
    }

    // Remember phone and address for the next order (best effort).
    try {
      await ref.read(authServiceProvider).updateProfile(
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );
      ref.invalidate(currentUserProvider);
    } catch (_) {}

    if (!mounted) return;
    context.go('${AppRoutes.orderSuccess}/$orderId');
  }

  @override
  Widget build(BuildContext context) {
    final List<CartItemModel> items = _snapshot ?? ref.watch(cartProvider);
    final double total = _snapshotTotal ?? ref.watch(cartTotalProvider);
    final isLoading = ref.watch(orderControllerProvider).isLoading;
    final ink = _ink(context);

    ref.watch(currentUserProvider).whenData(_prefill);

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
                          : context.go(AppRoutes.cart),
                      child: SizedBox(
                        width: 38,
                        height: 38,
                        child: AppCard(
                          radius: 18,
                          padding: EdgeInsets.zero,
                          child: Center(
                            child: Icon(Icons.arrow_back_ios_new_rounded,
                                size: 16, color: ink),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Checkout',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: items.isEmpty
                    ? const _EmptyCheckout()
                    : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    children: [
                      const _SectionTitle('Delivery details'),
                      _Field(
                        controller: _phoneController,
                        hint: 'Phone number (03XXXXXXXXX)',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          final value = (v ?? '').trim();
                          if (value.isEmpty) {
                            return 'Phone number is required';
                          }
                          if (!Helpers.isValidPhone(value)) {
                            return 'Enter a valid number (03XXXXXXXXX)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _Field(
                        controller: _addressController,
                        hint: 'Delivery address',
                        icon: Icons.location_on_outlined,
                        maxLines: 2,
                        validator: (v) =>
                            Helpers.validateRequired(v, 'Address'),
                      ),
                      const SizedBox(height: 22),
                      const _SectionTitle('Payment method'),
                      const _PaymentCard(),
                      const SizedBox(height: 22),
                      const _SectionTitle('Order summary'),
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            for (final item in items)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.menuItem.name} x${item.quantity}',
                                        style: TextStyle(
                                            fontSize: 13, color: ink),
                                      ),
                                    ),
                                    Text(
                                      Helpers.formatPrice(item.subtotal),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Divider(
                              height: 22,
                              color: ink.withValues(alpha: 0.12),
                            ),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                                Text(
                                  Helpers.formatPrice(total),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: _accent(context),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: AppButton(
                    label: 'Place order',
                    isLoading: isLoading,
                    onPressed: _placeOrder,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: _ink(context),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    final err = _err(context);
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );
    final idle = Colors.white.withValues(alpha: dark ? 0.16 : 0.9);

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      cursorColor: AppColors.orange,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: _ink(context),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14, color: _sub(context)),
        prefixIcon: Icon(icon, size: 20, color: AppColors.orange),
        filled: true,
        fillColor: Colors.white.withValues(alpha: dark ? 0.08 : 0.7),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: border(idle),
        focusedBorder: border(AppColors.orange, 1.6),
        errorBorder: border(err),
        focusedErrorBorder: border(err, 1.6),
        errorStyle: TextStyle(fontSize: 12, color: err),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.orange, width: 1.3),
      ),
      child: Row(
        children: [
          const Icon(Icons.payments_outlined, color: AppColors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Cash on delivery',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _ink(context),
              ),
            ),
          ),
          const Icon(Icons.check_circle_rounded, color: AppColors.orange),
        ],
      ),
    );
  }
}

class _EmptyCheckout extends StatelessWidget {
  const _EmptyCheckout();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_bag_outlined,
              size: 64, color: AppColors.orange.withValues(alpha: 0.6)),
          const SizedBox(height: 12),
          Text(
            'Your cart is empty',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _ink(context),
            ),
          ),
          const SizedBox(height: 18),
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