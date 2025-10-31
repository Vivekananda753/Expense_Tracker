import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_app/stores/budget_store.dart';
import 'package:expense_tracker_app/models/models.dart';

void main() {
  group('BudgetStore Unit Tests', () {
    late BudgetStore budgetStore;

    setUp(() {
      budgetStore = BudgetStore();
    });

    test('should initialize with empty budgets list', () {
      expect(budgetStore.budgets.length, 0);
    });

    test('should create budget map correctly', () {
      // Add some test budgets
      final budget1 = Budget(
        id: '1',
        categoryId: 'food',
        amount: 500.0,
        month: 1,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final budget2 = Budget(
        id: '2',
        categoryId: 'transport',
        amount: 300.0,
        month: 1,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      budgetStore.budgets.addAll([budget1, budget2]);

      final budgetMap = budgetStore.budgetMap;
      
      expect(budgetMap.length, 2);
      expect(budgetMap['food'], budget1);
      expect(budgetMap['transport'], budget2);
    });

    test('should get budget for category correctly', () {
      final budget = Budget(
        id: '1',
        categoryId: 'food',
        amount: 500.0,
        month: 1,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      budgetStore.budgets.add(budget);

      final foundBudget = budgetStore.getBudgetForCategory('food', 1, 2024);
      final notFoundBudget = budgetStore.getBudgetForCategory('nonexistent', 1, 2024);

      expect(foundBudget, budget);
      expect(notFoundBudget, null);
    });

    test('should get total budget for month correctly', () {
      final budget1 = Budget(
        id: '1',
        categoryId: 'food',
        amount: 500.0,
        month: 1,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final budget2 = Budget(
        id: '2',
        categoryId: 'transport',
        amount: 300.0,
        month: 1,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final budget3 = Budget(
        id: '3',
        categoryId: 'entertainment',
        amount: 200.0,
        month: 2,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      budgetStore.budgets.addAll([budget1, budget2, budget3]);

      final totalJan2024 = budgetStore.getTotalBudgetForMonth(1, 2024);
      final totalFeb2024 = budgetStore.getTotalBudgetForMonth(2, 2024);

      expect(totalJan2024, 800.0);
      expect(totalFeb2024, 200.0);
    });

    test('should check if budget is exceeded correctly', () {
      final budget = Budget(
        id: '1',
        categoryId: 'food',
        amount: 500.0,
        month: 1,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      budgetStore.budgets.add(budget);

      expect(budgetStore.isBudgetExceeded('food', 400.0, 1, 2024), false);
      expect(budgetStore.isBudgetExceeded('food', 500.0, 1, 2024), false);
      expect(budgetStore.isBudgetExceeded('food', 600.0, 1, 2024), true);
    });

    test('should calculate budget utilization correctly', () {
      final budget = Budget(
        id: '1',
        categoryId: 'food',
        amount: 500.0,
        month: 1,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      budgetStore.budgets.add(budget);

      expect(budgetStore.getBudgetUtilization('food', 250.0, 1, 2024), 50.0);
      expect(budgetStore.getBudgetUtilization('food', 500.0, 1, 2024), 100.0);
      expect(budgetStore.getBudgetUtilization('food', 750.0, 1, 2024), 150.0);
    });

    test('should get remaining budget correctly', () {
      final budget = Budget(
        id: '1',
        categoryId: 'food',
        amount: 500.0,
        month: 1,
        year: 2024,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      budgetStore.budgets.add(budget);

      expect(budgetStore.getRemainingBudget('food', 200.0, 1, 2024), 300.0);
      expect(budgetStore.getRemainingBudget('food', 500.0, 1, 2024), 0.0);
      expect(budgetStore.getRemainingBudget('food', 600.0, 1, 2024), 0.0); // Should not go negative
    });

    test('should handle budget for nonexistent category', () {
      expect(budgetStore.getBudgetForCategory('nonexistent', 1, 2024), null);
      expect(budgetStore.isBudgetExceeded('nonexistent', 100.0, 1, 2024), false);
      expect(budgetStore.getBudgetUtilization('nonexistent', 100.0, 1, 2024), 0.0);
      expect(budgetStore.getRemainingBudget('nonexistent', 100.0, 1, 2024), 0.0);
    });
  });
}
