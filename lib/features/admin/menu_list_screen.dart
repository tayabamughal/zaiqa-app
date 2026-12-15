import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/admin_glass.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/category_model.dart';
import '../../models/menu_item_model.dart';
import '../../providers/menu_provider.dart';

class MenuListScreen extends ConsumerStatefulWidget {
  const MenuListScreen({super.key});

  @override
  ConsumerState<MenuListScreen> createState() => _MenuListScreenState();
}

class _MenuListScreenState extends ConsumerState<MenuListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(menuItemsProvider);
    final categories =
        ref.watch(categoriesProvider).valueOrNull ?? <CategoryModel>[];
    final categoryNames = {for (final c in categories) c.id: c.name};
    final dark = adminIsDark(context);
    final ink = adminInk(context);
    final muted = adminMuted(context);

    return AdminBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: AdminFab(
          label: AppStrings.addItem,
          onPressed: () => context.push('/admin/menu/add'),
        ),
        body: SafeArea(
          child: Column(
            children: [
              AdminHeader(
                title: AppStrings.manageMenu,
                trailing: kDebugMode
                    ? IconButton(
                  tooltip: 'Load sample menu',
                  icon: Icon(Icons.cloud_upload_outlined,
                      size: 22, color: ink),
                  onPressed: () => context.push('/admin/seed'),
                )
                    : null,
              ),
              Expanded(
                child: itemsAsync.when(
                  loading: () => const LoadingView(),
                  error: (e, _) => ErrorView(message: e.toString()),
                  data: (items) {
                    if (items.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color:
                                AppColors.orange.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.restaurant_menu_rounded,
                                  size: 38, color: AppColors.orange),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No menu items yet',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap + to add your first dish.',
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ],
                        ),
                      );
                    }

                    final q = _query.trim().toLowerCase();
                    final shown = items
                        .where((i) =>
                    q.isEmpty || i.name.toLowerCase().contains(q))
                        .toList();
                    final unavailable =
                        items.where((i) => !i.isAvailable).length;

                    return Column(
                      children: [
                        // Search
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                          child: Container(
                            height: 50,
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
                                hintText: 'Search items',
                                hintStyle:
                                TextStyle(fontSize: 14.5, color: muted),
                                prefixIcon: Icon(Icons.search_rounded,
                                    size: 22, color: muted),
                                suffixIcon: _query.isEmpty
                                    ? null
                                    : IconButton(
                                  icon: Icon(Icons.close_rounded,
                                      size: 20, color: muted),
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
                                const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(22, 12, 22, 4),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              unavailable > 0
                                  ? '${items.length} items · $unavailable unavailable'
                                  : '${items.length} items',
                              style: TextStyle(fontSize: 12.5, color: muted),
                            ),
                          ),
                        ),
                        Expanded(
                          child: shown.isEmpty
                              ? Center(
                            child: Text(
                              'No items match your search',
                              style: TextStyle(
                                  fontSize: 14, color: muted),
                            ),
                          )
                              : ListView.separated(
                            keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(
                                16, 8, 16, 100),
                            itemCount: shown.length,
                            separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final item = shown[index];
                              return _MenuListTile(
                                item: item,
                                categoryName:
                                categoryNames[item.categoryId],
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuListTile extends ConsumerWidget {
  final MenuItemModel item;
  final String? categoryName;

  const _MenuListTile({required this.item, this.categoryName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ink = adminInk(context);
    final muted = adminMuted(context);
    final accent = adminAccent(context);

    final placeholder = Container(
      width: 64,
      height: 64,
      color: AppColors.orange.withValues(alpha: 0.14),
      child: Icon(Icons.lunch_dining_rounded,
          size: 28, color: AppColors.orange.withValues(alpha: 0.7)),
    );

    return Opacity(
      opacity: item.isAvailable ? 1 : 0.6,
      child: AdminCard(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: item.imageUrl.isEmpty
                      ? placeholder
                      : Image.network(
                    item.imageUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    loadingBuilder: (c, child, p) =>
                    p == null ? child : placeholder,
                    errorBuilder: (_, __, ___) => placeholder,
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
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        Helpers.formatPrice(item.price),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                      if (categoryName != null) ...[
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.orange.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            categoryName!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  children: [
                    AdminSwitch(
                      value: item.isAvailable,
                      onChanged: (value) => ref
                          .read(menuServiceProvider)
                          .toggleAvailability(item.id, value),
                    ),
                    Text(
                      item.isAvailable ? 'Available' : 'Hidden',
                      style: TextStyle(fontSize: 10.5, color: muted),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Divider(height: 1, color: muted.withValues(alpha: 0.2)),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () =>
                        context.push('/admin/menu/edit/${item.id}'),
                    icon: Icon(Icons.edit_outlined, size: 18, color: ink),
                    label: Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 22,
                  color: muted.withValues(alpha: 0.2),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _confirmDelete(context, ref),
                    icon: Icon(Icons.delete_outline_rounded,
                        size: 18, color: adminDanger(context)),
                    label: Text(
                      'Delete',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: adminDanger(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('Remove "${item.name}" from the menu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(menuServiceProvider).deleteMenuItem(item.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('"${item.name}" removed')),
              );
            },
            child: Text('Delete',
                style: TextStyle(color: adminDanger(context))),
          ),
        ],
      ),
    );
  }
}