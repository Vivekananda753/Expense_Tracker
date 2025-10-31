import 'package:mobx/mobx.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

part 'budget_store.g.dart';

/// MobX store for managing budget data and alerts
/// Handles budget operations, tracking, and notifications
class BudgetStore = _BudgetStore with _$BudgetStore;

abstract class _BudgetStore with Store {
  final StorageService _storageService = StorageService();

  @observable
  ObservableList<Budget> budgets = ObservableList<Budget>();

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @observable
  String? alertMessage;

  @computed
  Map<String, Budget> get budgetMap {
    final Map<String, Budget> map = {};
    for (final budget in budgets) {
      map[budget.categoryId] = budget;
    }
    return map;
  }

  @action
  Future<void> loadBudgets() async {
    try {
      isLoading = true;
      errorMessage = null;
      
      final budgetsData = await _storageService.getBudgets();
      budgets.clear();
      budgets.addAll(budgetsData);
    } catch (e) {
      errorMessage = 'Failed to load budgets: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> setBudget(String categoryId, double amount, int month, int year) async {
    try {
      isLoading = true;
      errorMessage = null;
      
      if (amount <= 0) {
        errorMessage = 'Budget amount must be greater than 0';
        return;
      }
      
      final existingBudget = budgets.firstWhere(
        (budget) => 
            budget.categoryId == categoryId && 
            budget.month == month && 
            budget.year == year,
        orElse: () => Budget(
          id: '',
          categoryId: '',
          amount: 0,
          month: 0,
          year: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      
      final budget = existingBudget.id.isEmpty
          ? Budget(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              categoryId: categoryId,
              amount: amount,
              month: month,
              year: year,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            )
          : existingBudget.copyWith(
              amount: amount,
              updatedAt: DateTime.now(),
            );
      
      await _storageService.saveBudget(budget);
      
      if (existingBudget.id.isEmpty) {
        budgets.add(budget);
      } else {
        final index = budgets.indexWhere((b) => b.id == existingBudget.id);
        if (index != -1) {
          budgets[index] = budget;
        }
      }
    } catch (e) {
      errorMessage = 'Failed to set budget: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> deleteBudget(String budgetId) async {
    try {
      isLoading = true;
      errorMessage = null;
      
      await _storageService.deleteBudget(budgetId);
      budgets.removeWhere((budget) => budget.id == budgetId);
    } catch (e) {
      errorMessage = 'Failed to delete budget: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  /// Get budget for a specific category and month
  Budget? getBudgetForCategory(String categoryId, int month, int year) {
    try {
      return budgets.firstWhere(
        (budget) => 
            budget.categoryId == categoryId && 
            budget.month == month && 
            budget.year == year,
      );
    } catch (e) {
      return null;
    }
  }

  /// Get total budget for a month
  double getTotalBudgetForMonth(int month, int year) {
    return budgets
        .where((budget) => budget.month == month && budget.year == year)
        .fold(0.0, (sum, budget) => sum + budget.amount);
  }

  /// Check if budget is exceeded for a category
  bool isBudgetExceeded(String categoryId, double spentAmount, int month, int year) {
    final budget = getBudgetForCategory(categoryId, month, year);
    if (budget == null) return false;
    return spentAmount > budget.amount;
  }

  /// Get budget utilization percentage
  double getBudgetUtilization(String categoryId, double spentAmount, int month, int year) {
    final budget = getBudgetForCategory(categoryId, month, year);
    if (budget == null || budget.amount == 0) return 0.0;
    return (spentAmount / budget.amount) * 100;
  }

  /// Check for budget alerts
  Future<void> checkBudgetAlerts(Map<String, double> categorySpending) async {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;
    
    alertMessage = null;
    
    for (final entry in categorySpending.entries) {
      final categoryId = entry.key;
      final spentAmount = entry.value;
      
      final budget = getBudgetForCategory(categoryId, currentMonth, currentYear);
      if (budget != null) {
        final utilization = getBudgetUtilization(categoryId, spentAmount, currentMonth, currentYear);
        
        if (utilization >= 100) {
          alertMessage = 'Budget exceeded for ${budget.categoryId}!';
          break;
        } else if (utilization >= 80) {
          alertMessage = 'Budget warning: ${utilization.toStringAsFixed(1)}% used for ${budget.categoryId}';
          break;
        }
      }
    }
  }

  /// Get remaining budget for a category
  double getRemainingBudget(String categoryId, double spentAmount, int month, int year) {
    final budget = getBudgetForCategory(categoryId, month, year);
    if (budget == null) return 0.0;
    return (budget.amount - spentAmount).clamp(0.0, double.infinity);
  }

  /// Get budget alerts for the current month
  List<BudgetAlert> getBudgetAlerts(int month, int year, Map<String, double> categorySpending) {
    final alerts = <BudgetAlert>[];
    
    for (final budget in budgets) {
      if (budget.month == month && budget.year == year) {
        final spent = categorySpending[budget.categoryId] ?? 0.0;
        final utilization = getBudgetUtilization(budget.categoryId, spent, month, year);
        
        if (utilization >= 120) {
          alerts.add(BudgetAlert(
            id: '${budget.id}_critical',
            categoryId: budget.categoryId,
            type: BudgetAlertType.critical,
            message: 'Critical: Budget exceeded by ${(utilization - 100).toStringAsFixed(1)}% for ${budget.categoryId}',
            amount: budget.amount,
            utilization: utilization,
          ));
        } else if (utilization >= 100) {
          alerts.add(BudgetAlert(
            id: '${budget.id}_exceeded',
            categoryId: budget.categoryId,
            type: BudgetAlertType.exceeded,
            message: 'Budget exceeded for ${budget.categoryId}',
            amount: budget.amount,
            utilization: utilization,
          ));
        } else if (utilization >= 80) {
          alerts.add(BudgetAlert(
            id: '${budget.id}_warning',
            categoryId: budget.categoryId,
            type: BudgetAlertType.warning,
            message: 'Approaching budget limit for ${budget.categoryId}',
            amount: budget.amount,
            utilization: utilization,
          ));
        }
      }
    }
    
    // Sort alerts by priority (critical first)
    alerts.sort((a, b) => b.priority.compareTo(a.priority));
    return alerts;
  }

  /// Check if any budget alerts exist for the current month
  bool hasBudgetAlerts(int month, int year, Map<String, double> categorySpending) {
    return getBudgetAlerts(month, year, categorySpending).isNotEmpty;
  }

  /// Get total budget alerts count
  int getBudgetAlertsCount(int month, int year, Map<String, double> categorySpending) {
    return getBudgetAlerts(month, year, categorySpending).length;
  }
}
