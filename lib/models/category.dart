/// Category model representing expense categories
/// Each category has predefined colors and icons for consistent UI
class Category {
  final String id;
  final String name;
  final String icon;
  final int color;
  final bool isDefault;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isDefault = false,
  });

  /// Create a copy of this category with updated fields
  Category copyWith({
    String? id,
    String? name,
    String? icon,
    int? color,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  /// Convert category to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'isDefault': isDefault,
    };
  }

  /// Create category from JSON data
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      color: json['color'] as int,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category &&
        other.id == id &&
        other.name == name &&
        other.icon == icon &&
        other.color == color &&
        other.isDefault == isDefault;
  }

  @override
  int get hashCode {
    return Object.hash(id, name, icon, color, isDefault);
  }

  @override
  String toString() {
    return 'Category(id: $id, name: $name, icon: $icon, color: $color)';
  }
}

/// Predefined expense categories with consistent styling
class ExpenseCategories {
  static const List<Category> defaultCategories = [
    Category(
      id: 'food',
      name: 'Food',
      icon: 'restaurant',
      color: 0xFF4CAF50,
      isDefault: true,
    ),
    Category(
      id: 'transport',
      name: 'Transport',
      icon: 'directions_car',
      color: 0xFF2196F3,
      isDefault: true,
    ),
    Category(
      id: 'entertainment',
      name: 'Entertainment',
      icon: 'movie',
      color: 0xFF9C27B0,
      isDefault: true,
    ),
    Category(
      id: 'shopping',
      name: 'Shopping',
      icon: 'shopping_bag',
      color: 0xFFFF9800,
      isDefault: true,
    ),
    Category(
      id: 'bills',
      name: 'Bills',
      icon: 'receipt',
      color: 0xFFF44336,
      isDefault: true,
    ),
    Category(
      id: 'healthcare',
      name: 'Healthcare',
      icon: 'local_hospital',
      color: 0xFFE91E63,
      isDefault: true,
    ),
    Category(
      id: 'education',
      name: 'Education',
      icon: 'school',
      color: 0xFF3F51B5,
      isDefault: true,
    ),
    Category(
      id: 'travel',
      name: 'Travel',
      icon: 'flight',
      color: 0xFF00BCD4,
      isDefault: true,
    ),
    Category(
      id: 'other',
      name: 'Other',
      icon: 'more_horiz',
      color: 0xFF607D8B,
      isDefault: true,
    ),
  ];

  /// Get category by ID
  static Category? getCategoryById(String id) {
    try {
      return defaultCategories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get all category names
  static List<String> getCategoryNames() {
    return defaultCategories.map((category) => category.name).toList();
  }
}
