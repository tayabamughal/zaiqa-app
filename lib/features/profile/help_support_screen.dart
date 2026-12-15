import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_card.dart';

// Restaurant contact details. Fill these in; a contact row is only shown
// when its value is not empty.
const String supportPhone = '';
const String supportEmail = '';
const String supportHours = '';

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  static const _faqs = <(String, String)>[
    (
    'How do I place an order?',
    'Browse the menu and tap + on the items you like, or tap the mic button and tell our AI waiter what you want. When you are ready, open your cart and tap Checkout.'
    ),
    (
    'How can I track my order?',
    'Open Orders from the bottom bar and select your order. You can follow it step by step: Received, Preparing, Out for delivery and Delivered.'
    ),
    (
    'What payment methods do you accept?',
    'We currently accept Cash on Delivery. You pay the delivery person when your order arrives.'
    ),
    (
    'Can I change or cancel my order?',
    'You can cancel an order from its tracking screen while it is still in the Received stage. Once the kitchen starts preparing it, please contact the restaurant.'
    ),
    (
    'How do I change my delivery address?',
    'Open Profile, tap the edit icon at the top, update your address and save. You can also change it at checkout before placing your order.'
    ),
    (
    'I forgot my password. What should I do?',
    'On the login screen, tap Forgot password. We will email you a link so you can set a new one.'
    ),
  ];

  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _copy(String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    final ink = _ink(context);
    final sub = _sub(context);

    final q = _query.trim().toLowerCase();
    final faqs = _faqs
        .where((f) =>
    q.isEmpty ||
        f.$1.toLowerCase().contains(q) ||
        f.$2.toLowerCase().contains(q))
        .toList();

    final hasContact = supportPhone.isNotEmpty ||
        supportEmail.isNotEmpty ||
        supportHours.isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            child: Column(
              children: [
                const _Header(title: 'Help & Support'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      Text(
                        'How can we help you?',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Find quick answers or get in touch with us.',
                        style: TextStyle(fontSize: 14, color: sub),
                      ),
                      const SizedBox(height: 16),

                      // Search
                      Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white
                              .withValues(alpha: dark ? 0.08 : 0.75),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white
                                .withValues(alpha: dark ? 0.14 : 0.9),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          cursorColor: AppColors.orange,
                          style: TextStyle(fontSize: 15, color: ink),
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: 'Search help topics',
                            hintStyle: TextStyle(fontSize: 14.5, color: sub),
                            prefixIcon: Icon(Icons.search_rounded,
                                size: 22, color: sub),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                              icon: Icon(Icons.close_rounded,
                                  size: 20, color: sub),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding:
                            const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // FAQs
                      Text(
                        'Frequently asked questions',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (faqs.isEmpty)
                        AppCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(Icons.search_off_rounded,
                                  size: 36,
                                  color: AppColors.orange
                                      .withValues(alpha: 0.7)),
                              const SizedBox(height: 10),
                              Text(
                                'No results found',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try a different word, or contact us below.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 13, color: sub),
                              ),
                            ],
                          ),
                        )
                      else
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                            child: Column(
                              children: [
                                for (var i = 0; i < faqs.length; i++) ...[
                                  if (i > 0)
                                    Divider(
                                      height: 1,
                                      indent: 16,
                                      endIndent: 16,
                                      color: ink.withValues(alpha: 0.12),
                                    ),
                                  ExpansionTile(
                                    key: ValueKey('${faqs[i].$1}$q'),
                                    initiallyExpanded:
                                    q.isNotEmpty || i == 0,
                                    tilePadding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    childrenPadding:
                                    const EdgeInsets.fromLTRB(
                                        16, 0, 16, 14),
                                    iconColor: AppColors.orange,
                                    collapsedIconColor: sub,
                                    shape: const Border(),
                                    collapsedShape: const Border(),
                                    expandedAlignment: Alignment.centerLeft,
                                    expandedCrossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    title: Text(
                                      faqs[i].$1,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: ink,
                                      ),
                                    ),
                                    children: [
                                      Text(
                                        faqs[i].$2,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          height: 1.45,
                                          color: sub,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 26),

                      // Contact
                      Text(
                        'Contact us',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Material(
                          color: Colors.transparent,
                          child: Column(
                            children: [
                              _ContactTile(
                                icon: Icons.mic_rounded,
                                title: 'Chat with our AI waiter',
                                subtitle:
                                'Quick help with the menu and your order',
                                trailing: true,
                                onTap: () => context.push(AppRoutes.assistant),
                              ),
                              if (supportPhone.isNotEmpty)
                                _ContactTile(
                                  icon: Icons.phone_outlined,
                                  title: supportPhone,
                                  subtitle: 'Call us · tap to copy',
                                  onTap: () =>
                                      _copy('Phone number', supportPhone),
                                ),
                              if (supportEmail.isNotEmpty)
                                _ContactTile(
                                  icon: Icons.mail_outline_rounded,
                                  title: supportEmail,
                                  subtitle: 'Email us · tap to copy',
                                  onTap: () => _copy('Email', supportEmail),
                                ),
                              if (supportHours.isNotEmpty)
                                _ContactTile(
                                  icon: Icons.schedule_rounded,
                                  title: supportHours,
                                  subtitle: 'Opening hours',
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (!hasContact) ...[
                        const SizedBox(height: 10),
                        Text(
                          'You can also ask the restaurant staff for help with your order.',
                          style: TextStyle(
                              fontSize: 12.5, height: 1.4, color: sub),
                        ),
                      ],
                      const SizedBox(height: 28),
                      Center(
                        child: Text(
                          '${AppStrings.appName} app',
                          style: TextStyle(fontSize: 12, color: sub),
                        ),
                      ),
                    ],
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

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool trailing;
  final VoidCallback? onTap;

  const _ContactTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.orange.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: AppColors.orange),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: _ink(context),
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
        subtitle!,
        style: TextStyle(fontSize: 12, color: _sub(context)),
      ),
      trailing: trailing
          ? Icon(Icons.chevron_right_rounded, color: _sub(context))
          : null,
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  const _Header({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 20, 0),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Back',
            child: GestureDetector(
              onTap: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.profile),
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
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _ink(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}