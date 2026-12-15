import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/loading_view.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/theme_provider.dart';

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _prefill(dynamic user) {
    if (_initialized || user == null) return;
    _nameController.text = user.name;
    _phoneController.text = user.phone;
    _addressController.text = user.address;
    _initialized = true;
  }

  Future<void> _saveChanges() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(authServiceProvider).updateProfile(
        name: name,
        phone: _phoneController.text,
        address: _addressController.text,
      );
      ref.invalidate(currentUserProvider);
      if (!mounted) return;
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorGeneric)),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleLogout() async {
    await ref.read(authControllerProvider.notifier).logout();
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      body: AppBackground(
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _header(),
                  Expanded(
                    child: userAsync.when(
                      data: (user) {
                        if (user == null) {
                          return Center(
                            child: Text('Not logged in',
                                style: TextStyle(color: _ink(context))),
                          );
                        }
                        _prefill(user);
                        return _content(user);
                      },
                      loading: () => const LoadingView(),
                      error: (e, _) => ErrorView(message: e.toString()),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                  child: _ProfileNavBar(cartCount: cartCount),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    final ink = _ink(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              AppStrings.profile,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 18, color: ink),
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.home),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: _isEditing
                  ? IconButton(
                icon: Icon(Icons.close_rounded, color: ink),
                onPressed: () => setState(() {
                  _isEditing = false;
                  _initialized = false;
                }),
              )
                  : IconButton(
                icon: Icon(Icons.edit_outlined, color: ink),
                onPressed: () => setState(() => _isEditing = true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(dynamic user) {
    final dark = _isDark(context);
    final ink = _ink(context);
    final sub = _sub(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        Center(
          child: Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: dark ? AppColors.darkCard : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: dark ? AppColors.darkBorder : AppColors.border,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppColors.orange,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            user.name,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Center(
          child: Text(
            user.email,
            style: TextStyle(fontSize: 12.5, color: sub),
          ),
        ),
        const SizedBox(height: 20),

        // Details card
        AppCard(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
          child: Column(
            children: [
              _field(_nameController, 'Full name', TextInputType.text),
              _field(_phoneController, 'Phone', TextInputType.phone),
              _field(_addressController, 'Delivery address',
                  TextInputType.streetAddress,
                  maxLines: 2),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_isEditing)
          AppButton(
            label: 'Save Changes',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _saveChanges,
          )
        else ...[
          // Appearance
          AppCard(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 12),
                const _ThemeSelector(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _MenuRow(
                  label: AppStrings.myOrders,
                  onTap: () => context.push(AppRoutes.myOrders),
                ),
                _MenuRow(
                  label: 'Notifications',
                  onTap: () => context.push(AppRoutes.notifications),
                ),
                _MenuRow(
                  label: 'Help & Support',
                  onTap: () => context.push(AppRoutes.help),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: _handleLogout,
              child: const Text(
                AppStrings.logout,
                style: TextStyle(
                  color: AppColors.orange,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _field(
      TextEditingController controller,
      String label,
      TextInputType type, {
        int maxLines = 1,
      }) {
    final ink = _ink(context);
    final sub = _sub(context);
    final line = UnderlineInputBorder(
      borderSide: BorderSide(color: ink.withValues(alpha: 0.12)),
    );
    return TextField(
      controller: controller,
      enabled: _isEditing,
      keyboardType: type,
      maxLines: maxLines,
      cursorColor: AppColors.orange,
      style: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 13, color: sub),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        enabledBorder: line,
        disabledBorder: line,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.orange, width: 1.5),
        ),
      ),
    );
  }
}

/// System / Light / Dark selector.
class _ThemeSelector extends ConsumerWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final dark = _isDark(context);

    Widget option(String label, IconData icon, ThemeMode value) {
      final selected = mode == value;
      final fg = selected ? Colors.white : _sub(context);
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ref.read(themeModeProvider.notifier).setMode(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: selected ? AppColors.orange : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.06)
            : AppColors.orangeTint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          option('System', Icons.phone_android_rounded, ThemeMode.system),
          option('Light', Icons.light_mode_rounded, ThemeMode.light),
          option('Dark', Icons.dark_mode_rounded, ThemeMode.dark),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _MenuRow({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: AppColors.orange,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: _ink(context),
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: _sub(context).withValues(alpha: 0.7)),
          ],
        ),
      ),
    );
  }
}

/// Glass nav bar with dots (Profile active).
class _ProfileNavBar extends StatelessWidget {
  final int cartCount;

  const _ProfileNavBar({required this.cartCount});

  static const _labels = ['Home', 'Cart', 'Orders', 'Profile'];
  static const _active = 3;

  void _go(BuildContext context, int i) {
    switch (i) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.push(AppRoutes.cart);
        break;
      case 2:
        context.push(AppRoutes.myOrders);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inactive = _sub(context);
    return AppCard(
      radius: 30,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: List.generate(4, (i) {
          final on = i == _active;
          final color = on ? AppColors.orange : inactive;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _go(context, i),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Badge(
                    isLabelVisible: i == 1 && cartCount > 0,
                    backgroundColor: AppColors.orange,
                    textColor: Colors.white,
                    label: Text('$cartCount'),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: on ? AppColors.orange : inactive,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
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
    );
  }
}