import 'package:mobx/mobx.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

part 'category_store.g.dart';

/// MobX store for managing expense categories
/// Handles category operations and predefined category management
class CategoryStore = _CategoryStore with _$CategoryStore;

abstract class _CategoryStore with Store {
  final StorageService _storageService = StorageService();

  @observable
  ObservableList<Category> categories = ObservableList<Category>();

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @computed
  List<Category> get defaultCategories => ExpenseCategories.defaultCategories;

  @computed
  List<Category> get customCategories {
    return categories.where((category) => !category.isDefault).toList();
  }

  @computed
  Map<String, Category> get categoryMap {
    final Map<String, Category> map = {};
    for (final category in categories) {
      map[category.id] = category;
    }
    return map;
  }

  @action
  Future<void> loadCategories() async {
    try {
      isLoading = true;
      errorMessage = null;
      
      // Load default categories
      categories.clear();
      categories.addAll(defaultCategories);
      
      // Load custom categories from storage
      final customCategoriesData = await _storageService.getCustomCategories();
      categories.addAll(customCategoriesData);
    } catch (e) {
      errorMessage = 'Failed to load categories: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> addCustomCategory(Category category) async {
    try {
      isLoading = true;
      errorMessage = null;
      
      await _storageService.saveCustomCategory(category);
      categories.add(category);
    } catch (e) {
      errorMessage = 'Failed to add category: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> updateCategory(Category category) async {
    try {
      isLoading = true;
      errorMessage = null;
      
      if (category.isDefault) {
        errorMessage = 'Cannot update default categories';
        return;
      }
      
      await _storageService.updateCustomCategory(category);
      
      final index = categories.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        categories[index] = category;
      }
    } catch (e) {
      errorMessage = 'Failed to update category: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> deleteCategory(String categoryId) async {
    try {
      isLoading = true;
      errorMessage = null;
      
      final category = categories.firstWhere((c) => c.id == categoryId);
      if (category.isDefault) {
        errorMessage = 'Cannot delete default categories';
        return;
      }
      
      await _storageService.deleteCustomCategory(categoryId);
      categories.removeWhere((c) => c.id == categoryId);
    } catch (e) {
      errorMessage = 'Failed to delete category: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  /// Get category by ID
  Category? getCategoryById(String id) {
    try {
      return categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get category name by ID
  String getCategoryName(String id) {
    final category = getCategoryById(id);
    return category?.name ?? 'Unknown';
  }

  /// Get category icon by ID
  String getCategoryIcon(String id) {
    final category = getCategoryById(id);
    return category?.icon ?? 'help_outline';
  }

  /// Get category color by ID
  int getCategoryColor(String id) {
    final category = getCategoryById(id);
    return category?.color ?? 0xFF607D8B;
  }

  /// Check if category exists
  bool categoryExists(String id) {
    return categories.any((category) => category.id == id);
  }

  /// Get all category names
  List<String> getAllCategoryNames() {
    return categories.map((category) => category.name).toList();
  }

  /// Get categories sorted by name
  List<Category> getCategoriesSortedByName() {
    final sortedCategories = List<Category>.from(categories);
    sortedCategories.sort((a, b) => a.name.compareTo(b.name));
    return sortedCategories;
  }
}
