import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'secure_storage_service.dart';

/// Service for handling data persistence using SharedPreferences
/// Manages storage and retrieval of expenses, categories, users, and budgets
class StorageService {
  static const String _expensesKey = 'expenses';
  static const String _categoriesKey = 'custom_categories';
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';
  static const String _budgetsKey = 'budgets';
  
  final SecureStorageService _secureStorage = SecureStorageService();

  /// Save an expense to storage
  Future<void> saveExpense(Expense expense) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expenses = await getExpenses();
      
      // Check if expense already exists (for updates)
      final existingIndex = expenses.indexWhere((e) => e.id == expense.id);
      if (existingIndex != -1) {
        expenses[existingIndex] = expense;
      } else {
        expenses.add(expense);
      }
      
      final expensesJson = expenses.map((e) => e.toJson()).toList();
      await prefs.setString(_expensesKey, jsonEncode(expensesJson));
    } catch (e) {
      throw Exception('Failed to save expense: $e');
    }
  }

  /// Get all expenses from storage
  Future<List<Expense>> getExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expensesString = prefs.getString(_expensesKey);
      
      if (expensesString == null) {
        return [];
      }
      
      final List<dynamic> expensesJson = jsonDecode(expensesString);
      return expensesJson.map((json) => Expense.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get expenses: $e');
    }
  }

  /// Update an existing expense
  Future<void> updateExpense(Expense expense) async {
    await saveExpense(expense); // Same as save since we handle updates in saveExpense
  }

  /// Delete an expense from storage
  Future<void> deleteExpense(String expenseId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final expenses = await getExpenses();
      
      expenses.removeWhere((expense) => expense.id == expenseId);
      
      final expensesJson = expenses.map((e) => e.toJson()).toList();
      await prefs.setString(_expensesKey, jsonEncode(expensesJson));
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  /// Save a custom category to storage
  Future<void> saveCustomCategory(Category category) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categories = await getCustomCategories();
      
      // Check if category already exists (for updates)
      final existingIndex = categories.indexWhere((c) => c.id == category.id);
      if (existingIndex != -1) {
        categories[existingIndex] = category;
      } else {
        categories.add(category);
      }
      
      final categoriesJson = categories.map((c) => c.toJson()).toList();
      await prefs.setString(_categoriesKey, jsonEncode(categoriesJson));
    } catch (e) {
      throw Exception('Failed to save category: $e');
    }
  }

  /// Get all custom categories from storage
  Future<List<Category>> getCustomCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categoriesString = prefs.getString(_categoriesKey);
      
      if (categoriesString == null) {
        return [];
      }
      
      final List<dynamic> categoriesJson = jsonDecode(categoriesString);
      return categoriesJson.map((json) => Category.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }

  /// Update a custom category
  Future<void> updateCustomCategory(Category category) async {
    await saveCustomCategory(category); // Same as save since we handle updates in saveCustomCategory
  }

  /// Delete a custom category from storage
  Future<void> deleteCustomCategory(String categoryId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final categories = await getCustomCategories();
      
      categories.removeWhere((category) => category.id == categoryId);
      
      final categoriesJson = categories.map((c) => c.toJson()).toList();
      await prefs.setString(_categoriesKey, jsonEncode(categoriesJson));
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  /// Save a user to storage
  Future<void> saveUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final users = await getUsers();
      
      // Check if user already exists (for updates)
      final existingIndex = users.indexWhere((u) => u.id == user.id);
      if (existingIndex != -1) {
        users[existingIndex] = user;
      } else {
        users.add(user);
      }
      
      final usersJson = users.map((u) => u.toJson()).toList();
      await prefs.setString(_usersKey, jsonEncode(usersJson));
    } catch (e) {
      throw Exception('Failed to save user: $e');
    }
  }

  /// Save a user with password securely
  Future<void> saveUserWithPassword(User user, String password) async {
    try {
      // Save user data to regular storage
      await saveUser(user);
      
      // Save password to secure storage
      await _secureStorage.storeUserPassword(user.id, password);
    } catch (e) {
      throw Exception('Failed to save user with password: $e');
    }
  }

  /// Get all users from storage
  Future<List<User>> getUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersString = prefs.getString(_usersKey);
      
      if (usersString == null) {
        return [];
      }
      
      final List<dynamic> usersJson = jsonDecode(usersString);
      return usersJson.map((json) => User.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get users: $e');
    }
  }

  /// Get user by email
  Future<User?> getUserByEmail(String email) async {
    try {
      final users = await getUsers();
      return users.firstWhere(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
        orElse: () => User(
          id: '',
          email: '',
          name: '',
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        ),
      );
    } catch (e) {
      return null;
    }
  }

  /// Validate user password
  Future<bool> validateUserPassword(String userId, String password) async {
    try {
      final storedPassword = await _secureStorage.getUserPassword(userId);
      return storedPassword == password;
    } catch (e) {
      return false;
    }
  }

  /// Validate user credentials (email and password)
  Future<User?> validateUserCredentials(String email, String password) async {
    try {
      final user = await getUserByEmail(email);
      if (user == null || user.id.isEmpty) {
        return null;
      }
      
      final isValidPassword = await validateUserPassword(user.id, password);
      return isValidPassword ? user : null;
    } catch (e) {
      return null;
    }
  }

  /// Update a user
  Future<void> updateUser(User user) async {
    await saveUser(user); // Same as save since we handle updates in saveUser
  }

  /// Get current logged-in user
  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userString = prefs.getString(_currentUserKey);
      
      if (userString == null) {
        return null;
      }
      
      final userJson = jsonDecode(userString);
      return User.fromJson(userJson);
    } catch (e) {
      return null;
    }
  }

  /// Set current logged-in user
  Future<void> setCurrentUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    } catch (e) {
      throw Exception('Failed to set current user: $e');
    }
  }

  /// Clear current user session
  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserKey);
    } catch (e) {
      throw Exception('Failed to clear session: $e');
    }
  }

  /// Clear user session and secure data
  Future<void> clearUserSession(String userId) async {
    try {
      await clearSession();
      await _secureStorage.clearUserData(userId);
    } catch (e) {
      throw Exception('Failed to clear user session: $e');
    }
  }

  /// Set remember me preference
  Future<void> setRememberMe(bool remember) async {
    try {
      await _secureStorage.setRememberMe(remember);
    } catch (e) {
      throw Exception('Failed to set remember me: $e');
    }
  }

  /// Get remember me preference
  Future<bool> getRememberMe() async {
    try {
      return await _secureStorage.getRememberMe();
    } catch (e) {
      return false;
    }
  }

  /// Store user credentials for auto-login
  Future<void> storeUserCredentials(String userId, String email, String password) async {
    try {
      await _secureStorage.storeUserCredentials(userId, email, password);
    } catch (e) {
      throw Exception('Failed to store user credentials: $e');
    }
  }

  /// Get stored user credentials for auto-login
  Future<Map<String, String>?> getStoredUserCredentials(String userId) async {
    try {
      return await _secureStorage.getUserCredentials(userId);
    } catch (e) {
      return null;
    }
  }

  /// Save a budget to storage
  Future<void> saveBudget(Budget budget) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final budgets = await getBudgets();
      
      // Check if budget already exists (for updates)
      final existingIndex = budgets.indexWhere((b) => b.id == budget.id);
      if (existingIndex != -1) {
        budgets[existingIndex] = budget;
      } else {
        budgets.add(budget);
      }
      
      final budgetsJson = budgets.map((b) => b.toJson()).toList();
      await prefs.setString(_budgetsKey, jsonEncode(budgetsJson));
    } catch (e) {
      throw Exception('Failed to save budget: $e');
    }
  }

  /// Get all budgets from storage
  Future<List<Budget>> getBudgets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final budgetsString = prefs.getString(_budgetsKey);
      
      if (budgetsString == null) {
        return [];
      }
      
      final List<dynamic> budgetsJson = jsonDecode(budgetsString);
      return budgetsJson.map((json) => Budget.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get budgets: $e');
    }
  }

  /// Delete a budget from storage
  Future<void> deleteBudget(String budgetId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final budgets = await getBudgets();
      
      budgets.removeWhere((budget) => budget.id == budgetId);
      
      final budgetsJson = budgets.map((b) => b.toJson()).toList();
      await prefs.setString(_budgetsKey, jsonEncode(budgetsJson));
    } catch (e) {
      throw Exception('Failed to delete budget: $e');
    }
  }

  /// Clear all data (for testing or reset purposes)
  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_expensesKey);
      await prefs.remove(_categoriesKey);
      await prefs.remove(_usersKey);
      await prefs.remove(_currentUserKey);
      await prefs.remove(_budgetsKey);
    } catch (e) {
      throw Exception('Failed to clear all data: $e');
    }
  }
}
