import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/menu_item_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/order_provider.dart';

/// Theme-aware colors for the home screen (light + dark).
class _HC {
  final bool isDark;
  const _HC(this.isDark);

  factory _HC.of(BuildContext context) =>
      _HC(Theme.of(context).brightness == Brightness.dark);

  Color get card => isDark ? AppColors.darkCard : Colors.white;
  Color get nav => isDark ? AppColors.darkCard : Colors.white;

  Color get text => isDark ? AppColors.darkText : AppColors.brown;
  Color get muted => isDark ? AppColors.darkMuted : AppColors.muted;
  Color get navIdle => isDark ? AppColors.darkMuted : AppColors.muted;

  Color get stroke =>
      isDark ? Colors.white.withValues(alpha: 0.10) : AppColors.border;
  Color get field =>
      isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white;

  Color get shimmerBase => isDark ? AppColors.darkBorder : AppColors.border;
  Color get shimmerLight =>
      isDark ? const Color(0xFF4A3C34) : AppColors.cream;

  Color tint(double a) => text.withValues(alpha: a);

  List<BoxShadow> get softShadow => isDark
      ? const []
      : [
    BoxShadow(
      color: AppColors.brown.withValues(alpha: 0.07),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}

String? _timeLabel(int minutes) =>
    minutes <= 0 ? null : '$minutes–${minutes + 5} min';

bool _hasRating(MenuItemModel item) => item.rating > 0;

MenuItemModel? _findDeal(List<MenuItemModel> items) {
  for (final i in items) {
    final t = '${i.name} ${i.tags.join(' ')}'.toLowerCase();
    if (t.contains('deal') || t.contains('combo')) return i;
  }
  return null;
}

String? _badgeFor(MenuItemModel item) {
  final t = item.tags.map((e) => e.toLowerCase()).toList();
  if (t.contains('bestseller')) return 'Bestseller';
  if (t.contains('spicy')) return 'Spicy';
  if (t.contains('new')) return 'New';
  return null;
}

void _addToCart(BuildContext context, WidgetRef ref, MenuItemModel item) {
  final c = _HC.of(context);
  HapticFeedback.lightImpact();
  ref.read(cartProvider.notifier).addItem(item);
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.isDark ? AppColors.darkCard : AppColors.brown,
      duration: const Duration(milliseconds: 1300),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      content: Text(
        '${item.name} added to cart',
        style: const TextStyle(color: AppColors.darkText),
      ),
    ),
  );
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TextEditingController _searchController;
  final FocusNode _searchFocus = FocusNode();

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechReady = false;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: ref.read(menuSearchQueryProvider));
    _searchFocus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _speech.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  void _showMessage(String text) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
        _HC.of(context).isDark ? AppColors.darkCard : AppColors.brown,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        content: Text(
          text,
          style: const TextStyle(color: AppColors.darkText),
        ),
      ),
    );
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }

    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'done' || status == 'notListening') {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (!mounted) return;
          setState(() => _listening = false);
        },
      );
    }

    if (!mounted) return;
    if (!_speechReady) {
      _showMessage('Voice search is not available. Please allow the microphone.');
      return;
    }

    HapticFeedback.lightImpact();
    FocusScope.of(context).unfocus();
    setState(() => _listening = true);

    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;
        final words = result.recognizedWords;
        _searchController.value = TextEditingValue(
          text: words,
          selection: TextSelection.collapsed(offset: words.length),
        );
        ref.read(menuSearchQueryProvider.notifier).state = words;
      },
      listenFor: const Duration(seconds: 12),
      pauseFor: const Duration(seconds: 3),
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    final isDark = c.isDark;

    final userAsync = ref.watch(currentUserProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final itemsAsync = ref.watch(filteredMenuItemsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final query = ref.watch(menuSearchQueryProvider);

    // Full menu (not filtered): used for category photos and "order again".
    final allItems = ref.watch(menuItemsProvider).maybeWhen<List<MenuItemModel>>(
      data: (l) => l,
      orElse: () => const <MenuItemModel>[],
    );

    String categoryImage(String catId, String iconUrl) {
      if (iconUrl.isNotEmpty) return iconUrl;
      for (final i in allItems) {
        if (i.categoryId == catId && i.imageUrl.isNotEmpty) return i.imageUrl;
      }
      return '';
    }

    // Items the user already ordered before (newest first).
    final reorder = ref.watch(userOrdersProvider).maybeWhen<List<MenuItemModel>>(
      data: (orders) {
        final sorted = [...orders]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final seen = <String>{};
        final out = <MenuItemModel>[];
        for (final o in sorted) {
          if (o.status == 'cancelled') continue;
          for (final e in o.items) {
            final m = allItems
                .where((i) => i.id == e.itemId && i.isAvailable)
                .firstOrNull;
            if (m != null && seen.add(m.id)) out.add(m);
          }
          if (out.length >= 8) break;
        }
        return out;
      },
      orElse: () => const <MenuItemModel>[],
    );

    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    final firstName = _capitalize(userAsync.maybeWhen(
      data: (u) => (u?.name ?? '').trim().split(' ').first,
      orElse: () => '',
    ));
    final initial = firstName.isEmpty ? '' : firstName[0].toUpperCase();

    final filtering = query.isNotEmpty || selectedCategory.isNotEmpty;

    final List<Widget> bodySlivers = itemsAsync.when<List<Widget>>(
      data: (items) {
        if (items.isEmpty) {
          return [
            SliverToBoxAdapter(child: _EmptyState(searching: query.isNotEmpty))
          ];
        }

        if (filtering) {
          return [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ResultTile(item: items[index]),
                  ),
                  childCount: items.length,
                ),
              ),
            ),
          ];
        }

        final byRating = items.where(_hasRating).toList()
          ..sort((a, b) => b.rating.compareTo(a.rating));
        final byTime = items.where((i) => i.prepMinutes > 0).toList()
          ..sort((a, b) => a.prepMinutes.compareTo(b.prepMinutes));
        final byPrice = [...items]..sort((a, b) => a.price.compareTo(b.price));

        // Photos for the banners come from the menu itself.
        final withPhoto = items.where((i) => i.imageUrl.isNotEmpty).toList();

        return [
          SliverToBoxAdapter(
            child: _BannerCarousel(
              deal: _findDeal(items),
              photos: withPhoto,
            ),
          ),
          if (reorder.isNotEmpty)
            SliverToBoxAdapter(
              child: _HorizontalSection(
                title: 'Order it again',
                subtitle: 'Your past favourites',
                items: reorder,
              ),
            ),
          SliverToBoxAdapter(
            child: _FeaturedSection(
              title: 'Popular right now',
              subtitle: 'Most loved by our customers',
              items: byRating.take(6).toList(),
            ),
          ),
          const SliverToBoxAdapter(child: _AiWaiterCard()),
          SliverToBoxAdapter(
            child: _HorizontalSection(
              title: 'Quick bites',
              subtitle: 'Ready in no time',
              items: byTime.take(8).toList(),
            ),
          ),
          SliverToBoxAdapter(
            child: _HorizontalSection(
              title: 'Easy on the pocket',
              subtitle: 'Great taste, small price',
              items: byPrice.take(8).toList(),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 26),
              child: _SectionTitle(
                title: 'All dishes',
                subtitle: 'Everything on our menu',
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                    (context, index) => _MiniCard(item: items[index]),
                childCount: items.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 214,
              ),
            ),
          ),
        ];
      },
      loading: () => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: const SizedBox(height: 170, child: _ShimmerBox()),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 214,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) => const SizedBox(
                width: 156,
                child: _SkeletonCard(),
              ),
            ),
          ),
        ),
      ],
      error: (e, _) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 40),
            child: ErrorView(
              message: 'Could not load the menu. Please check your connection.',
              onRetry: () => ref.invalidate(menuItemsProvider),
            ),
          ),
        ),
      ],
    );

    final focused = _searchFocus.hasFocus || _listening;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          bottomNavigationBar: keyboardOpen ? null : const _DarkNavBar(),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: keyboardOpen
              ? null
              : _AiFab(onTap: () => context.push(AppRoutes.assistant)),
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                firstName.isEmpty
                                    ? _greeting()
                                    : '${_greeting()}, $firstName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: c.text,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'What are you craving today?',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: c.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _RoundIconButton(
                          icon: Icons.notifications_none_rounded,
                          onTap: () => context.push(AppRoutes.notifications),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => context.push(AppRoutes.profile),
                          child: Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.orangeLight,
                                  AppColors.orange
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                  AppColors.orange.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: initial.isEmpty
                                ? const Icon(Icons.person_outline_rounded,
                                color: Colors.white, size: 22)
                                : Text(
                              initial,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 350.ms).slideY(begin: -0.1),
                ),

                // Search + mic
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 52,
                            decoration: BoxDecoration(
                              color: c.field,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: focused ? AppColors.orange : c.stroke,
                                width: focused ? 1.5 : 1,
                              ),
                              boxShadow: focused
                                  ? [
                                BoxShadow(
                                  color: AppColors.orange
                                      .withValues(alpha: 0.20),
                                  blurRadius: 16,
                                ),
                              ]
                                  : c.softShadow,
                            ),
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocus,
                              textInputAction: TextInputAction.search,
                              cursorColor: AppColors.orange,
                              style: TextStyle(fontSize: 15, color: c.text),
                              onChanged: (value) => ref
                                  .read(menuSearchQueryProvider.notifier)
                                  .state = value,
                              decoration: InputDecoration(
                                hintText: _listening
                                    ? 'Listening...'
                                    : 'Search dishes...',
                                hintStyle:
                                TextStyle(fontSize: 14.5, color: c.muted),
                                prefixIcon: Icon(Icons.search_rounded,
                                    size: 24,
                                    color: focused
                                        ? AppColors.orange
                                        : c.tint(0.85)),
                                suffixIcon: query.isNotEmpty
                                    ? IconButton(
                                  icon: Icon(Icons.close_rounded,
                                      size: 20, color: c.muted),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref
                                        .read(menuSearchQueryProvider
                                        .notifier)
                                        .state = '';
                                  },
                                )
                                    : null,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding:
                                const EdgeInsets.symmetric(vertical: 15),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _Pressable(
                          onTap: _toggleMic,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.orangeLight,
                                  AppColors.orange
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.orange.withValues(
                                      alpha: _listening ? 0.75 : 0.45),
                                  blurRadius: _listening ? 26 : 18,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              _listening
                                  ? Icons.stop_rounded
                                  : Icons.mic_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 80.ms, duration: 350.ms)
                      .slideY(begin: 0.08),
                ),

                // Categories with real photos
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 112,
                    child: categoriesAsync.maybeWhen(
                      data: (categories) => ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                        children: [
                          _CategoryButton(
                            label: 'All',
                            selected: selectedCategory.isEmpty,
                            onTap: () => ref
                                .read(selectedCategoryProvider.notifier)
                                .state = '',
                            child: const _AllDots(),
                          ),
                          ...categories.map(
                                (cat) => _CategoryButton(
                              label: cat.name,
                              selected: selectedCategory == cat.id,
                              imageUrl: categoryImage(cat.id, cat.iconUrl),
                              emoji: _emojiFor(cat.name),
                              onTap: () => ref
                                  .read(selectedCategoryProvider.notifier)
                                  .state = cat.id,
                            ),
                          ),
                        ],
                      ),
                      orElse: () => const SizedBox.shrink(),
                    ),
                  ).animate().fadeIn(delay: 160.ms, duration: 350.ms),
                ),

                if (query.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
                      child: Text(
                        'Results for "$query"',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                ...bodySlivers,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small tap effect: card shrinks a little while pressed.
class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  const _Pressable({required this.child, this.onTap, this.scale = 0.96});

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    return _Pressable(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.card,
          border: Border.all(color: c.stroke),
          boxShadow: c.softShadow,
        ),
        child: Icon(icon, size: 22, color: c.text),
      ),
    );
  }
}

/// Small round AI button (icon only, pulses softly). Opens the AI waiter.
class _AiFab extends StatelessWidget {
  final VoidCallback onTap;

  const _AiFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      scale: 0.9,
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.orangeLight, AppColors.orange],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withValues(alpha: 0.45),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(Icons.auto_awesome_rounded,
            color: Colors.white, size: 26),
      ),
    )
        .animate(onPlay: (ctrl) => ctrl.repeat(reverse: true))
        .scaleXY(
      begin: 1,
      end: 1.07,
      duration: 1300.ms,
      curve: Curves.easeInOut,
    );
  }
}

/// Photo banners at the top. Swipe, or they change by themselves.
class _BannerCarousel extends StatefulWidget {
  final MenuItemModel? deal;
  final List<MenuItemModel> photos;

  const _BannerCarousel({required this.deal, required this.photos});

  @override
  State<_BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<_BannerCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _page = 0;
  int _count = 1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients || _count < 2) return;
      final next = (_page + 1) % _count;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String _photo(int i) =>
      widget.photos.isEmpty ? '' : widget.photos[i % widget.photos.length].imageUrl;

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);

    // NOTE: "Flat 20% OFF" is a sample offer. Replace it with a real offer
    // (later it can come from the admin panel / Firestore).
    final pages = <Widget>[
      _BannerPage(
        tag: 'LIMITED TIME',
        title: 'Flat 20% OFF',
        subtitle: 'On your first order',
        imageUrl: _photo(0),
      ),
      if (widget.deal != null)
        _BannerPage(
          tag: 'DEAL OF THE DAY',
          title: widget.deal!.name,
          subtitle: Helpers.formatPrice(widget.deal!.price),
          imageUrl: widget.deal!.imageUrl.isNotEmpty
              ? widget.deal!.imageUrl
              : _photo(1),
          onTap: () => context.push('/item/${widget.deal!.id}'),
        ),
      _BannerPage(
        tag: 'AI WAITER',
        title: 'Just say what you want',
        subtitle: 'Order by voice or text',
        imageUrl: _photo(2),
        onTap: () => context.push(AppRoutes.assistant),
      ),
    ];
    _count = pages.length;

    return Column(
      children: [
        SizedBox(
          height: 172,
          child: PageView(
            controller: _controller,
            padEnds: true,
            onPageChanged: (i) => setState(() => _page = i),
            children: pages,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(pages.length, (i) {
            final on = i == _page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: on ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: on ? AppColors.orange : c.tint(0.25),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }
}

class _BannerPage extends StatelessWidget {
  final String tag;
  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback? onTap;

  const _BannerPage({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: AppColors.brown,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl.isNotEmpty) _FoodImage(url: imageUrl),
            // Dark fade from the left so the text is always readable.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withValues(alpha: 0.78),
                    Colors.black.withValues(alpha: 0.25),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 90, 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 0.7,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionTitle({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 4,
            height: subtitle == null ? 18 : 34,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: c.text,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 12, color: c.muted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Big photo cards (the main "popular" row).
class _FeaturedSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<MenuItemModel> items;

  const _FeaturedSection({
    required this.title,
    required this.items,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: title, subtitle: subtitle),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final card = SizedBox(
                  width: 250,
                  child: _FeatureCard(item: items[index]),
                );
                if (index > 2) return card;
                return card
                    .animate()
                    .fadeIn(delay: (80 * index).ms, duration: 380.ms)
                    .slideX(begin: 0.12);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends ConsumerWidget {
  final MenuItemModel item;

  const _FeatureCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge = _badgeFor(item);
    final time = _timeLabel(item.prepMinutes);
    return _Pressable(
      scale: 0.97,
      onTap: () => context.push('/item/${item.id}'),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: AppColors.brown,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _FoodImage(url: item.imageUrl),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.80),
                  ],
                  stops: const [0.40, 1],
                ),
              ),
            ),
            if (badge != null)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            if (_hasRating(item))
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: Color(0xFFFFB300)),
                      const SizedBox(width: 3),
                      Text(
                        item.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            Helpers.formatPrice(item.price),
                            if (time != null) time,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _AddButton(
                    size: 36,
                    onTap: () => _addToCart(context, ref, item),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card that introduces the AI waiter.
class _AiWaiterCard extends StatelessWidget {
  const _AiWaiterCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
      child: _Pressable(
        scale: 0.98,
        onTap: () {
          HapticFeedback.lightImpact();
          context.push(AppRoutes.assistant);
        },
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3E2A22), Color(0xFF7A4520)],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withValues(alpha: 0.25),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                top: -30,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.orange.withValues(alpha: 0.22),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'AI WAITER',
                              style: TextStyle(
                                fontSize: 10.5,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Say it. We\'ll build your order.',
                            style: TextStyle(
                              fontSize: 19,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Order by voice or text and get your bill instantly.',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.3,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.orangeLight, AppColors.orange],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.orange.withValues(alpha: 0.55),
                            blurRadius: 22,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.mic_rounded,
                          color: Colors.white, size: 34),
                    )
                        .animate(onPlay: (ctrl) => ctrl.repeat(reverse: true))
                        .scaleXY(
                      begin: 1,
                      end: 1.1,
                      duration: 1200.ms,
                      curve: Curves.easeInOut,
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

class _FoodImage extends StatelessWidget {
  final String url;

  const _FoodImage({required this.url});

  @override
  Widget build(BuildContext context) {
    const placeholder = _ShimmerBox();
    if (url.isEmpty) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (ctx, child, p) => p == null ? child : placeholder,
      errorBuilder: (_, __, ___) => Container(
        color: AppColors.orange.withValues(alpha: 0.10),
        child: Icon(
          Icons.lunch_dining_rounded,
          size: 38,
          color: AppColors.orange.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;

  const _AddButton({required this.onTap, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      scale: 0.85,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.orangeLight, AppColors.orange],
          ),
          borderRadius: BorderRadius.circular(size * 0.34),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(Icons.add_rounded, size: size * 0.64, color: Colors.white),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final MenuItemModel item;
  final double fontSize;

  const _MetaRow({required this.item, this.fontSize = 11});

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    final hasRating = _hasRating(item);
    final time = _timeLabel(item.prepMinutes);

    final parts = <String>[
      if (hasRating) item.rating.toStringAsFixed(1),
      if (time != null) time,
    ];

    if (parts.isEmpty) {
      return Text(
        'New',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: AppColors.orange,
        ),
      );
    }

    return Row(
      children: [
        if (hasRating) ...[
          Icon(Icons.star_rounded,
              size: fontSize + 2, color: const Color(0xFFFFB300)),
          const SizedBox(width: 3),
        ],
        Flexible(
          child: Text(
            parts.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: fontSize, color: c.muted),
          ),
        ),
      ],
    );
  }
}

class _HorizontalSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<MenuItemModel> items;

  const _HorizontalSection({
    required this.title,
    required this.items,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: title, subtitle: subtitle),
          const SizedBox(height: 12),
          SizedBox(
            height: 214,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final card = SizedBox(
                  width: 156,
                  child: _MiniCard(item: items[index]),
                );
                if (index > 3) return card;
                return card
                    .animate()
                    .fadeIn(delay: (70 * index).ms, duration: 350.ms)
                    .slideX(begin: 0.12);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends ConsumerWidget {
  final MenuItemModel item;

  const _MiniCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = _HC.of(context);
    final badge = _badgeFor(item);
    return _Pressable(
      scale: 0.97,
      onTap: () => context.push('/item/${item.id}'),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.stroke),
          boxShadow: c.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _FoodImage(url: item.imageUrl),
                    if (badge != null)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _MetaRow(item: item, fontSize: 11),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Helpers.formatPrice(item.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.orange,
                      ),
                    ),
                  ),
                  _AddButton(
                    size: 30,
                    onTap: () => _addToCart(context, ref, item),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultTile extends ConsumerWidget {
  final MenuItemModel item;

  const _ResultTile({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = _HC.of(context);
    return _Pressable(
      scale: 0.98,
      onTap: () => context.push('/item/${item.id}'),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.stroke),
          boxShadow: c.softShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 84,
                height: 84,
                child: _FoodImage(url: item.imageUrl),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _MetaRow(item: item, fontSize: 11.5),
                  const SizedBox(height: 6),
                  Text(
                    Helpers.formatPrice(item.price),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _AddButton(
              size: 36,
              onTap: () => _addToCart(context, ref, item),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

String _emojiFor(String name) {
  final n = name.toLowerCase();
  if (n.contains('shawarma') || n.contains('wrap')) return '🌯';
  if (n.contains('burger')) return '🍔';
  if (n.contains('pizza')) return '🍕';
  if (n.contains('roll') || n.contains('sandwich')) return '🥪';
  if (n.contains('salan') ||
      n.contains('desi') ||
      n.contains('roti') ||
      n.contains('karahi') ||
      n.contains('biryani')) {
    return '🍛';
  }
  if (n.contains('fries') || n.contains('side') || n.contains('snack')) {
    return '🍟';
  }
  if (n.contains('deal') || n.contains('combo')) return '🎁';
  if (n.contains('dessert') ||
      n.contains('ice') ||
      n.contains('sweet') ||
      n.contains('cake')) {
    return '🍰';
  }
  if (n.contains('coffee') || n.contains('tea')) return '☕';
  if (n.contains('drink') ||
      n.contains('juice') ||
      n.contains('shake') ||
      n.contains('beverage')) {
    return '🥤';
  }
  return '🍽️';
}

class _AllDots extends StatelessWidget {
  const _AllDots();

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    Widget dot(Color col) => Container(
      width: 15,
      height: 15,
      decoration: BoxDecoration(color: col, shape: BoxShape.circle),
    );
    final grey = c.tint(0.55);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          dot(grey),
          const SizedBox(width: 6),
          dot(AppColors.orange),
        ]),
        const SizedBox(height: 6),
        Row(mainAxisSize: MainAxisSize.min, children: [
          dot(AppColors.orange),
          const SizedBox(width: 6),
          dot(grey),
        ]),
      ],
    );
  }
}

/// Round category button. Shows a small food photo when there is one,
/// otherwise the emoji (or the custom child, like the "All" dots).
class _CategoryButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? child;
  final String imageUrl;
  final String emoji;

  const _CategoryButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.child,
    this.imageUrl = '',
    this.emoji = '🍽️',
  });

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);

    final Widget inner = child ??
        (imageUrl.isEmpty
            ? Text(emoji, style: const TextStyle(fontSize: 30))
            : ClipOval(
          child: Image.network(
            imageUrl,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Text(emoji, style: const TextStyle(fontSize: 30)),
          ),
        ));

    return _Pressable(
      scale: 0.92,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: SizedBox(
        width: 82,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 66,
              height: 66,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.card,
                border: Border.all(
                  color: selected ? AppColors.orange : c.stroke,
                  width: selected ? 2.5 : 1,
                ),
                boxShadow: selected
                    ? [
                  BoxShadow(
                    color: AppColors.orange.withValues(alpha: 0.40),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
                    : c.softShadow,
              ),
              child: inner,
            ),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.orange : c.tint(0.78),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkNavBar extends StatelessWidget {
  const _DarkNavBar();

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

  void _go(BuildContext context, int i) {
    switch (i) {
      case 1:
        context.push(AppRoutes.cart);
        break;
      case 2:
        context.push(AppRoutes.myOrders);
        break;
      case 3:
        context.push(AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    return Consumer(
      builder: (context, ref, _) {
        final cartCount = ref.watch(cartItemCountProvider);
        return Container(
          decoration: BoxDecoration(
            color: c.nav,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border(top: BorderSide(color: c.stroke)),
            boxShadow: c.isDark
                ? null
                : [
              BoxShadow(
                color: AppColors.brown.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 70,
              child: Row(
                children: List.generate(4, (i) {
                  final on = i == 0;
                  final color = on ? AppColors.orange : c.navIdle;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _go(context, i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 54,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: on
                                  ? AppColors.orange.withValues(alpha: 0.14)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Badge(
                              isLabelVisible: i == 1 && cartCount > 0,
                              backgroundColor: AppColors.orange,
                              textColor: Colors.white,
                              label: Text('$cartCount'),
                              child: Icon(on ? _active[i] : _idle[i],
                                  color: color, size: 26),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _labels[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                              on ? FontWeight.w700 : FontWeight.w500,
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
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool searching;

  const _EmptyState({required this.searching});

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search_off_rounded,
                color: AppColors.orange, size: 34),
          ),
          const SizedBox(height: 16),
          Text(
            'No items found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            searching
                ? 'Try a different word or pick another category.'
                : 'This category has no items yet.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.stroke),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: const SizedBox.expand(child: _ShimmerBox()),
      ),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox();

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _HC.of(context);
    final base = c.shimmerBase;
    final light = c.shimmerLight;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1.6 + 3.2 * t, -0.3),
              end: Alignment(-0.6 + 3.2 * t, 0.3),
              colors: [base, light, base],
              stops: const [0.2, 0.5, 0.8],
            ),
          ),
        );
      },
    );
  }
}