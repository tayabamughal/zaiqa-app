import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/admin_glass.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/category_model.dart';
import '../../models/menu_item_model.dart';
import '../../providers/menu_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    void submit(BuildContext dialogContext) {
      final name = controller.text.trim();
      if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a category name')),
        );
        return;
      }
      ref.read(menuServiceProvider).addCategory(
        CategoryModel(id: '', name: name),
      );
      Navigator.pop(dialogContext);
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Add category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          cursorColor: AppColors.orange,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => submit(dialogContext),
          decoration: InputDecoration(
            labelText: 'Category name',
            floatingLabelStyle: TextStyle(color: adminAccent(context)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide:
              const BorderSide(color: AppColors.orange, width: 1.6),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => submit(dialogContext),
            child: Text('Add', style: TextStyle(color: adminAccent(context))),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, WidgetRef ref, CategoryModel category) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete category?'),
        content: Text(
          'Remove "${category.name}"? Items in this category will not be deleted, but they will need a new category.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(menuServiceProvider).deleteCategory(category.id);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('"${category.name}" removed')),
              );
            },
            child: Text('Delete',
                style: TextStyle(color: adminDanger(context))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final items = ref.watch(menuItemsProvider).valueOrNull ?? <MenuItemModel>[];
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final ink = adminInk(context);
    final muted = adminMuted(context);

    int countFor(String id) => items.where((i) => i.categoryId == id).length;

    return AdminBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: AdminFab(
          label: 'Add category',
          onPressed: () => _showAddDialog(context, ref),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const AdminHeader(title: 'Categories'),
              Expanded(
                child: categoriesAsync.when(
                  data: (categories) {
                    if (categories.isEmpty) {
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
                              child: const Icon(Icons.category_outlined,
                                  size: 38, color: AppColors.orange),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No categories yet',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap + to add your first category.',
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.separated(
                      padding:
                      EdgeInsets.fromLTRB(20, 18, 20, 96 + safeBottom),
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final count = countFor(category.id);
                        return AdminCard(
                          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.orange
                                      .withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.category_outlined,
                                    size: 20, color: AppColors.orange),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      category.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        color: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      count == 1 ? '1 item' : '$count items',
                                      style: TextStyle(
                                          fontSize: 12.5, color: muted),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: Icon(Icons.delete_outline_rounded,
                                    color: adminDanger(context)),
                                onPressed: () =>
                                    _confirmDelete(context, ref, category),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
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
}