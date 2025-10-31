import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_app/stores/expense_store.dart';
import 'package:expense_tracker_app/models/models.dart';

void main() {
  group('ExpenseStore Unit Tests', () {
    late ExpenseStore expenseStore;

    setUp(() {
      expenseStore = ExpenseStore();
    });

    test('should initialize with empty expenses list', () {
      expect(expenseStore.expenses.length, 0);
      expect(expenseStore.filteredExpenses.length, 0);
    });

    test('should calculate total expenses correctly', () {
      // Add test expenses
      final expense1 = Expense(
        id: '1',
        title: 'Test 1',
        description: 'Test',
        amount: 100.0,
        categoryId: 'food',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final expense2 = Expense(
        id: '2',
        title: 'Test 2',
        description: 'Test',
        amount: 50.0,
        categoryId: 'transport',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expenseStore.expenses.addAll([expense1, expense2]);
      expenseStore.filteredExpenses.addAll([expense1, expense2]);

      expect(expenseStore.totalExpenses, 150.0);
    });

    test('should filter expenses by category', () {
      final expense1 = Expense(
        id: '1',
        title: 'Food Expense',
        description: 'Test',
        amount: 100.0,
        categoryId: 'food',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final expense2 = Expense(
        id: '2',
        title: 'Transport Expense',
        description: 'Test',
        amount: 50.0,
        categoryId: 'transport',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expenseStore.expenses.addAll([expense1, expense2]);
      
      expenseStore.setCategoryFilter('food');
      
      expect(expenseStore.filteredExpenses.length, 1);
      expect(expenseStore.filteredExpenses.first.categoryId, 'food');
    });

    test('should filter expenses by date range', () {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final lastWeek = now.subtract(const Duration(days: 7));

      final expense1 = Expense(
        id: '1',
        title: 'Recent Expense',
        description: 'Test',
        amount: 100.0,
        categoryId: 'food',
        date: now,
        createdAt: now,
        updatedAt: now,
      );

      final expense2 = Expense(
        id: '2',
        title: 'Old Expense',
        description: 'Test',
        amount: 50.0,
        categoryId: 'food',
        date: lastWeek,
        createdAt: lastWeek,
        updatedAt: lastWeek,
      );

      expenseStore.expenses.addAll([expense1, expense2]);
      
      expenseStore.setDateRangeFilter(yesterday, now);
      
      expect(expenseStore.filteredExpenses.length, 1);
      expect(expenseStore.filteredExpenses.first.id, '1');
    });

    test('should clear filters correctly', () {
      final expense1 = Expense(
        id: '1',
        title: 'Test 1',
        description: 'Test',
        amount: 100.0,
        categoryId: 'food',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expenseStore.expenses.add(expense1);
      expenseStore.setCategoryFilter('food');
      
      expect(expenseStore.selectedCategoryId, 'food');
      expect(expenseStore.filteredExpenses.length, 1);
      
      expenseStore.clearFilters();
      
      expect(expenseStore.selectedCategoryId, '');
      expect(expenseStore.startDate, null);
      expect(expenseStore.endDate, null);
    });

    test('should calculate category-wise expenses correctly', () {
      final expense1 = Expense(
        id: '1',
        title: 'Food 1',
        description: 'Test',
        amount: 100.0,
        categoryId: 'food',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final expense2 = Expense(
        id: '2',
        title: 'Food 2',
        description: 'Test',
        amount: 50.0,
        categoryId: 'food',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final expense3 = Expense(
        id: '3',
        title: 'Transport',
        description: 'Test',
        amount: 75.0,
        categoryId: 'transport',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expenseStore.expenses.addAll([expense1, expense2, expense3]);
      expenseStore.filteredExpenses.addAll([expense1, expense2, expense3]);

      final categoryTotals = expenseStore.categoryWiseExpenses;
      
      expect(categoryTotals['food'], 150.0);
      expect(categoryTotals['transport'], 75.0);
    });

    test('should get expenses for specific month', () {
      final now = DateTime.now();
      final lastMonth = DateTime(now.year, now.month - 1, 1);

      final expense1 = Expense(
        id: '1',
        title: 'This Month',
        description: 'Test',
        amount: 100.0,
        categoryId: 'food',
        date: now,
        createdAt: now,
        updatedAt: now,
      );

      final expense2 = Expense(
        id: '2',
        title: 'Last Month',
        description: 'Test',
        amount: 50.0,
        categoryId: 'food',
        date: lastMonth,
        createdAt: lastMonth,
        updatedAt: lastMonth,
      );

      expenseStore.expenses.addAll([expense1, expense2]);

      final thisMonthExpenses = expenseStore.getExpensesForMonth(now.year, now.month);
      final lastMonthExpenses = expenseStore.getExpensesForMonth(lastMonth.year, lastMonth.month);

      expect(thisMonthExpenses.length, 1);
      expect(lastMonthExpenses.length, 1);
    });

    test('should get expenses for specific category', () {
      final expense1 = Expense(
        id: '1',
        title: 'Food Expense',
        description: 'Test',
        amount: 100.0,
        categoryId: 'food',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final expense2 = Expense(
        id: '2',
        title: 'Transport Expense',
        description: 'Test',
        amount: 50.0,
        categoryId: 'transport',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expenseStore.expenses.addAll([expense1, expense2]);

      final foodExpenses = expenseStore.getExpensesForCategory('food');
      final transportExpenses = expenseStore.getExpensesForCategory('transport');

      expect(foodExpenses.length, 1);
      expect(transportExpenses.length, 1);
      expect(foodExpenses.first.categoryId, 'food');
      expect(transportExpenses.first.categoryId, 'transport');
    });

    test('should calculate total expenses for period', () {
      final now = DateTime.now();
      final start = now.subtract(const Duration(days: 5));
      final end = now.add(const Duration(days: 5));

      final expense1 = Expense(
        id: '1',
        title: 'In Period',
        description: 'Test',
        amount: 100.0,
        categoryId: 'food',
        date: now,
        createdAt: now,
        updatedAt: now,
      );

      final expense2 = Expense(
        id: '2',
        title: 'Out of Period',
        description: 'Test',
        amount: 50.0,
        categoryId: 'food',
        date: now.subtract(const Duration(days: 10)),
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 10)),
      );

      expenseStore.expenses.addAll([expense1, expense2]);

      final totalInPeriod = expenseStore.getTotalExpensesForPeriod(start, end);
      
      expect(totalInPeriod, 100.0);
    });
  });
}
