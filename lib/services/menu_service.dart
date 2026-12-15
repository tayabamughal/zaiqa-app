import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item_model.dart';
import '../models/category_model.dart';

class MenuService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _menuItems => _firestore.collection('menu_items');
  CollectionReference get _categories => _firestore.collection('categories');

  // Categories
  Stream<List<CategoryModel>> getCategories() {
    return _categories.orderBy('sortOrder').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CategoryModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      ))
          .toList();
    });
  }

  Future<void> addCategory(CategoryModel category) async {
    await _categories.add(category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    await _categories.doc(id).delete();
  }

  // Menu items
  Stream<List<MenuItemModel>> getMenuItems() {
    return _menuItems.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      ))
          .toList();
    });
  }

  Stream<List<MenuItemModel>> getMenuItemsByCategory(String categoryId) {
    return _menuItems
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      ))
          .toList();
    });
  }

  Future<MenuItemModel?> getMenuItemById(String id) async {
    final doc = await _menuItems.doc(id).get();
    if (!doc.exists) return null;
    return MenuItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  Future<List<MenuItemModel>> getAllMenuItemsOnce() async {
    final snapshot = await _menuItems.get();
    return snapshot.docs
        .map((doc) => MenuItemModel.fromMap(
      doc.data() as Map<String, dynamic>,
      doc.id,
    ))
        .toList();
  }

  Future<String> addMenuItem(MenuItemModel item) async {
    final doc = await _menuItems.add(item.toMap());
    return doc.id;
  }

  Future<void> updateMenuItem(MenuItemModel item) async {
    await _menuItems.doc(item.id).update(item.toMap());
  }

  Future<void> deleteMenuItem(String id) async {
    await _menuItems.doc(id).delete();
  }

  Future<void> toggleAvailability(String id, bool isAvailable) async {
    await _menuItems.doc(id).update({'isAvailable': isAvailable});
  }

  List<MenuItemModel> searchItems(List<MenuItemModel> items, String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return items;
    return items
        .where((item) =>
    item.name.toLowerCase().contains(q) ||
        item.description.toLowerCase().contains(q))
        .toList();
  }
}