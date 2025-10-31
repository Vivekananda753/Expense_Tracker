import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_app/stores/category_store.dart';
import 'package:expense_tracker_app/models/models.dart';

void main() {
  group('CategoryStore Unit Tests', () {
    late CategoryStore categoryStore;

    setUp(() {
      categoryStore = CategoryStore();
    });

    test('should initialize with empty categories list', () {
      expect(categoryStore.categories.length, 0);
      expect(categoryStore.customCategories.length, 0);
    });

    test('should have default categories available', () {
      expect(categoryStore.defaultCategories.length, greaterThan(0));
      
      // Check if default categories contain expected categories
      final categoryNames = categoryStore.defaultCategories.map((c) => c.name).toList();
      expect(categoryNames, contains('Food'));
      expect(categoryNames, contains('Transport'));
      expect(categoryNames, contains('Entertainment'));
    });

    test('should create category map correctly', () {
      // Add some test categories
      final category1 = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );

      final category2 = Category(
        id: 'transport',
        name: 'Transport',
        icon: 'directions_car',
        color: 0xFF2196F3,
      );

      categoryStore.categories.addAll([category1, category2]);

      final categoryMap = categoryStore.categoryMap;
      
      expect(categoryMap.length, 2);
      expect(categoryMap['food'], category1);
      expect(categoryMap['transport'], category2);
    });

    test('should get category by ID correctly', () {
      final category = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );

      categoryStore.categories.add(category);

      final foundCategory = categoryStore.getCategoryById('food');
      final notFoundCategory = categoryStore.getCategoryById('nonexistent');

      expect(foundCategory, category);
      expect(notFoundCategory, null);
    });

    test('should get category name by ID correctly', () {
      final category = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );

      categoryStore.categories.add(category);

      expect(categoryStore.getCategoryName('food'), 'Food');
      expect(categoryStore.getCategoryName('nonexistent'), 'Unknown');
    });

    test('should get category icon by ID correctly', () {
      final category = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );

      categoryStore.categories.add(category);

      expect(categoryStore.getCategoryIcon('food'), 'restaurant');
      expect(categoryStore.getCategoryIcon('nonexistent'), 'help_outline');
    });

    test('should get category color by ID correctly', () {
      final category = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );

      categoryStore.categories.add(category);

      expect(categoryStore.getCategoryColor('food'), 0xFF4CAF50);
      expect(categoryStore.getCategoryColor('nonexistent'), 0xFF607D8B);
    });

    test('should check if category exists correctly', () {
      final category = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );

      categoryStore.categories.add(category);

      expect(categoryStore.categoryExists('food'), true);
      expect(categoryStore.categoryExists('nonexistent'), false);
    });

    test('should get all category names correctly', () {
      final category1 = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );

      final category2 = Category(
        id: 'transport',
        name: 'Transport',
        icon: 'directions_car',
        color: 0xFF2196F3,
      );

      categoryStore.categories.addAll([category1, category2]);

      final categoryNames = categoryStore.getAllCategoryNames();
      
      expect(categoryNames.length, 2);
      expect(categoryNames, contains('Food'));
      expect(categoryNames, contains('Transport'));
    });

    test('should get categories sorted by name correctly', () {
      final category1 = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );

      final category2 = Category(
        id: 'transport',
        name: 'Transport',
        icon: 'directions_car',
        color: 0xFF2196F3,
      );

      final category3 = Category(
        id: 'entertainment',
        name: 'Entertainment',
        icon: 'movie',
        color: 0xFF9C27B0,
      );

      categoryStore.categories.addAll([category1, category2, category3]);

      final sortedCategories = categoryStore.getCategoriesSortedByName();
      
      expect(sortedCategories.length, 3);
      expect(sortedCategories[0].name, 'Entertainment');
      expect(sortedCategories[1].name, 'Food');
      expect(sortedCategories[2].name, 'Transport');
    });

    test('should separate default and custom categories correctly', () {
      final defaultCategory = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
        isDefault: true,
      );

      final customCategory = Category(
        id: 'custom',
        name: 'Custom',
        icon: 'help_outline',
        color: 0xFF607D8B,
        isDefault: false,
      );

      categoryStore.categories.addAll([defaultCategory, customCategory]);

      expect(categoryStore.customCategories.length, 1);
      expect(categoryStore.customCategories.first, customCategory);
    });
  });
}
