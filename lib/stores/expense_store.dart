import 'package:mobx/mobx.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

part 'expense_store.g.dart';

/// MobX store for managing expense data and operations
/// Handles CRUD operations, filtering, and analytics calculations
class ExpenseStore = _ExpenseStore with _$ExpenseStore;

abstract class _ExpenseStore with Store {
  final StorageService _storageService = StorageService();

  @observable
  ObservableList<Expense> expenses = ObservableList<Expense>();

  @observable
  ObservableList<Expense> filteredExpenses = ObservableList<Expense>();

  @observable
  String selectedCategoryId = '';

  @observable
  DateTime? startDate;

  @observable
  DateTime? endDate;

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @computed
  double get totalExpenses {
    return filteredExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  @computed
  double get monthlyExpenses {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    
    return expenses
        .where((expense) => 
            expense.date.isAfter(startOfMonth.subtract(const Duration(days: 1))) &&
            expense.date.isBefore(endOfMonth.add(const Duration(days: 1))))
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  @computed
  Map<String, double> get categoryWiseExpenses {
    final Map<String, double> categoryTotals = {};
    
    for (final expense in filteredExpenses) {
      categoryTotals[expense.categoryId] = 
          (categoryTotals[expense.categoryId] ?? 0.0) + expense.amount;
    }
    
    return categoryTotals;
  }

  @computed
  List<Expense> get recentExpenses {
    final sortedExpenses = List<Expense>.from(filteredExpenses);
    sortedExpenses.sort((a, b) => b.date.compareTo(a.date));
    return sortedExpenses.take(10).toList();
  }

  @action
  Future<void> loadExpenses() async {
    try {
      isLoading = true;
      errorMessage = null;
      
      final expensesData = await _storageService.getExpenses();
      expenses.clear();
      expenses.addAll(expensesData);
      
      _applyFilters();
    } catch (e) {
      errorMessage = 'Failed to load expenses: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> addExpense(Expense expense) async {
    try {
      isLoading = true;
      errorMessage = null;
      
      await _storageService.saveExpense(expense);
      expenses.add(expense);
      _applyFilters();
    } catch (e) {
      errorMessage = 'Failed to add expense: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> updateExpense(Expense expense) async {
    try {
      isLoading = true;
      errorMessage = null;
      
      await _storageService.updateExpense(expense);
      
      final index = expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        expenses[index] = expense;
        _applyFilters();
      }
    } catch (e) {
      errorMessage = 'Failed to update expense: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> deleteExpense(String expenseId) async {
    try {
      isLoading = true;
      errorMessage = null;
      
      await _storageService.deleteExpense(expenseId);
      expenses.removeWhere((expense) => expense.id == expenseId);
      _applyFilters();
    } catch (e) {
      errorMessage = 'Failed to delete expense: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  void setCategoryFilter(String categoryId) {
    selectedCategoryId = categoryId;
    _applyFilters();
  }

  @action
  void setDateRangeFilter(DateTime? start, DateTime? end) {
    startDate = start;
    endDate = end;
    _applyFilters();
  }

  @action
  void clearFilters() {
    selectedCategoryId = '';
    startDate = null;
    endDate = null;
    _applyFilters();
  }

  @action
  void _applyFilters() {
    filteredExpenses.clear();
    
    for (final expense in expenses) {
      bool shouldInclude = true;
      
      // Apply category filter
      if (selectedCategoryId.isNotEmpty && expense.categoryId != selectedCategoryId) {
        shouldInclude = false;
      }
      
      // Apply date range filter
      if (startDate != null && expense.date.isBefore(startDate!)) {
        shouldInclude = false;
      }
      
      if (endDate != null && expense.date.isAfter(endDate!)) {
        shouldInclude = false;
      }
      
      if (shouldInclude) {
        filteredExpenses.add(expense);
      }
    }
  }

  /// Get expenses for a specific month
  List<Expense> getExpensesForMonth(int year, int month) {
    return expenses.where((expense) {
      return expense.date.year == year && expense.date.month == month;
    }).toList();
  }

  /// Get expenses for a specific category
  List<Expense> getExpensesForCategory(String categoryId) {
    return expenses.where((expense) => expense.categoryId == categoryId).toList();
  }

  /// Calculate total expenses for a specific period
  double getTotalExpensesForPeriod(DateTime start, DateTime end) {
    return expenses
        .where((expense) => 
            expense.date.isAfter(start.subtract(const Duration(days: 1))) &&
            expense.date.isBefore(end.add(const Duration(days: 1))))
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  /// Get monthly total for a specific month and year
  double getMonthlyTotal(int month, int year) {
    return expenses
        .where((expense) => 
            expense.date.month == month && expense.date.year == year)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  /// Get category monthly total for a specific category, month and year
  double getCategoryMonthlyTotal(String categoryId, int month, int year) {
    return expenses
        .where((expense) => 
            expense.categoryId == categoryId &&
            expense.date.month == month && 
            expense.date.year == year)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }
}
