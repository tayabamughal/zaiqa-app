import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/admin_glass.dart';
import '../../models/menu_item_model.dart';
import '../../providers/menu_provider.dart';

class AddEditItemScreen extends ConsumerStatefulWidget {
  final String? itemId; // null = adding a new item

  const AddEditItemScreen({super.key, this.itemId});

  @override
  ConsumerState<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends ConsumerState<AddEditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _tagsController = TextEditingController();
  String? _selectedCategoryId;
  bool _isAvailable = true;
  bool _isSaving = false;
  bool _prefilled = false;

  bool get _isEditing => widget.itemId != null;

  @override
  void initState() {
    super.initState();
    // Rebuild so the image preview follows the URL field.
    _imageUrlController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _prefill(MenuItemModel? item) {
    if (_prefilled || item == null) return;
    _nameController.text = item.name;
    _descriptionController.text = item.description;
    _priceController.text = item.price.toString();
    _imageUrlController.text = item.imageUrl;
    _tagsController.text = item.tags.join(', ');
    _selectedCategoryId = item.categoryId;
    _isAvailable = item.isAvailable;
    _prefilled = true;
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final menuService = ref.read(menuServiceProvider);

    try {
      if (_isEditing) {
        final existing = ref.read(menuItemByIdProvider(widget.itemId!))!;
        await menuService.updateMenuItem(existing.copyWith(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: double.parse(_priceController.text.trim()),
          imageUrl: _imageUrlController.text.trim(),
          categoryId: _selectedCategoryId!,
          isAvailable: _isAvailable,
          tags: tags,
        ));
      } else {
        await menuService.addMenuItem(MenuItemModel(
          id: '',
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          price: double.parse(_priceController.text.trim()),
          imageUrl: _imageUrlController.text.trim(),
          categoryId: _selectedCategoryId!,
          isAvailable: _isAvailable,
          tags: tags,
        ));
      }

      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _imagePreview(BuildContext context) {
    final url = _imageUrlController.text.trim();
    final dark = adminIsDark(context);

    Widget empty(String text) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_outlined,
              size: 34, color: AppColors.orange.withValues(alpha: 0.7)),
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(fontSize: 12.5, color: adminMuted(context)),
          ),
        ],
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 150,
        width: double.infinity,
        color: Colors.white.withValues(alpha: dark ? 0.06 : 0.6),
        child: url.isEmpty
            ? empty('Image preview')
            : Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (c, child, p) => p == null
              ? child
              : const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.orange),
            ),
          ),
          errorBuilder: (_, __, ___) => empty('Could not load image'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final dark = adminIsDark(context);

    if (_isEditing) {
      final item = ref.watch(menuItemByIdProvider(widget.itemId!));
      _prefill(item);
    }

    return AdminBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              AdminHeader(title: _isEditing ? 'Edit Item' : 'Add Item'),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    children: [
                      _imagePreview(context),
                      const SizedBox(height: 16),
                      AdminField(
                        controller: _nameController,
                        label: 'Item Name',
                        validator: (v) => Helpers.validateRequired(v, 'Name'),
                      ),
                      const SizedBox(height: 14),
                      AdminField(
                        controller: _descriptionController,
                        label: 'Description',
                        maxLines: 3,
                        validator: (v) =>
                            Helpers.validateRequired(v, 'Description'),
                      ),
                      const SizedBox(height: 14),
                      AdminField(
                        controller: _priceController,
                        label: 'Price (Rs.)',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Price is required';
                          }
                          if (double.tryParse(v.trim()) == null) {
                            return 'Enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      categoriesAsync.when(
                        data: (categories) => DropdownButtonFormField<String>(
                          initialValue: _selectedCategoryId,
                          decoration:
                          adminInputDecoration(context, label: 'Category'),
                          borderRadius: BorderRadius.circular(16),
                          dropdownColor:
                          dark ? AppColors.darkCard : Colors.white,
                          iconEnabledColor: adminMuted(context),
                          style: TextStyle(
                            fontSize: 15,
                            color: adminInk(context),
                          ),
                          items: categories
                              .map((c) => DropdownMenuItem(
                              value: c.id, child: Text(c.name)))
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _selectedCategoryId = value),
                        ),
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) => Text(
                          'Could not load categories',
                          style: TextStyle(color: adminDanger(context)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AdminField(
                        controller: _imageUrlController,
                        label: 'Image URL (optional)',
                        hint: 'Paste a Cloudinary/image link',
                      ),
                      const SizedBox(height: 14),
                      AdminField(
                        controller: _tagsController,
                        label: 'Tags (comma separated)',
                        hint: 'e.g. spicy, bestseller',
                      ),
                      const SizedBox(height: 14),
                      AdminCard(
                        padding: const EdgeInsets.fromLTRB(18, 8, 10, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Available',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: adminInk(context),
                                ),
                              ),
                            ),
                            AdminSwitch(
                              value: _isAvailable,
                              onChanged: (value) =>
                                  setState(() => _isAvailable = value),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: AdminButton(
              label: _isEditing ? 'Save Changes' : 'Add Item',
              isLoading: _isSaving,
              onPressed: _isSaving ? null : _handleSave,
            ),
          ),
        ),
      ),
    );
  }
}