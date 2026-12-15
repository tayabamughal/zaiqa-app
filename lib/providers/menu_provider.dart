
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/menu_item_model.dart';
import '../models/category_model.dart';
import '../services/menu_service.dart';
import 'package:collection/collection.dart';

final menuServiceProvider = Provider<MenuService>((ref) => MenuService());

final categoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  return ref.watch(menuServiceProvider).getCategories();
});

final menuItemsProvider = StreamProvider<List<MenuItemModel>>((ref) {
  return ref.watch(menuServiceProvider).getMenuItems();
});

/// Selected category filter on the home screen ('' = all)
final selectedCategoryProvider = StateProvider<String>((ref) => '');

/// Search query on the home screen
final menuSearchQueryProvider = StateProvider<String>((ref) => '');

/// Final filtered list the home screen actually displays:
/// applies category filter + search query on top of the live menu stream.
final filteredMenuItemsProvider = Provider<AsyncValue<List<MenuItemModel>>>((ref) {
  final menuAsync = ref.watch(menuItemsProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final query = ref.watch(menuSearchQueryProvider);
  final menuService = ref.watch(menuServiceProvider);

  return menuAsync.whenData((items) {
    var filtered = items.where((item) => item.isAvailable).toList();

    if (selectedCategory.isNotEmpty) {
      filtered = filtered.where((item) => item.categoryId == selectedCategory).toList();
    }

    if (query.isNotEmpty) {
      filtered = menuService.searchItems(filtered, query);
    }

    return filtered;
  });
});

/// Look up a single item by id from the live menu stream (used on
/// the item detail screen without a separate Firestore read).
final menuItemByIdProvider = Provider.family<MenuItemModel?, String>((ref, id) {
  final menuAsync = ref.watch(menuItemsProvider);
  return menuAsync.maybeWhen(
    data: (items) => items.where((item) => item.id == id).firstOrNull,
    orElse: () => null,
  );
});