class CategoryModel {
  final String id;
  final String name;
  final String iconUrl;
  final int sortOrder;

  CategoryModel({
    required this.id,
    required this.name,
    this.iconUrl = '',
    this.sortOrder = 0,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoryModel(
      id: id,
      name: map['name'] ?? '',
      iconUrl: map['iconUrl'] ?? '',
      sortOrder: map['sortOrder'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'iconUrl': iconUrl,
      'sortOrder': sortOrder,
    };
  }

  CategoryModel copyWith({
    String? name,
    String? iconUrl,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}