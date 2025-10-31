
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../stores/stores.dart';
import '../models/models.dart';

/// Budget calculator widget that helps users set realistic budgets
class BudgetCalculatorWidget extends StatefulWidget {
  const BudgetCalculatorWidget({super.key});

  @override
  State<BudgetCalculatorWidget> createState() => _BudgetCalculatorWidgetState();
}

class _BudgetCalculatorWidgetState extends State<BudgetCalculatorWidget> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Observer(
      builder: (context) {
        final expenseStore = Provider.of<ExpenseStore>(context);
        final categoryStore = Provider.of<CategoryStore>(context);
        final budgetStore = Provider.of<BudgetStore>(context);
        
        // Calculate spending patterns for the last 3 months
        final spendingPatterns = _calculateSpendingPatterns(expenseStore.expenses);
        
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calculate,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Smart Budget Calculator',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                Text(
                  'Based on your spending patterns, here are recommended budgets:',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Category-wise budget recommendations
                ...spendingPatterns.entries.map((entry) {
                  final categoryId = entry.key;
                  final pattern = entry.value;
                  final category = categoryStore.categories.firstWhere(
                    (cat) => cat.id == categoryId,
                    orElse: () => categoryStore.categories.first,
                  );
                  
                  return _buildCategoryRecommendation(
                    theme,
                    category,
                    pattern,
                    budgetStore,
                  );
                }).toList(),
                
                if (spendingPatterns.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.analytics,
                            size: 48,
                            color: theme.colorScheme.onSurface.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No spending data available',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add some expenses to get budget recommendations',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.5),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                
                const SizedBox(height: 16),
                
                // Quick actions
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _applyAllRecommendations(budgetStore, spendingPatterns);
                        },
                        icon: const Icon(Icons.auto_fix_high),
                        label: const Text('Apply All'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _clearAllBudgets(budgetStore);
                        },
                        icon: const Icon(Icons.clear_all),
                        label: const Text('Clear All'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Calculate spending patterns for each category
  Map<String, SpendingPattern> _calculateSpendingPatterns(List<Expense> expenses) {
    final patterns = <String, SpendingPattern>{};
    final now = DateTime.now();
    
    // Get expenses from last 3 months
    final threeMonthsAgo = DateTime(now.year, now.month - 3, 1);
    final recentExpenses = expenses.where((expense) => 
        expense.date.isAfter(threeMonthsAgo)).toList();
    
    // Group by category
    final categoryExpenses = <String, List<Expense>>{};
    for (final expense in recentExpenses) {
      categoryExpenses.putIfAbsent(expense.categoryId, () => []).add(expense);
    }
    
    // Calculate patterns for each category
    for (final entry in categoryExpenses.entries) {
      final categoryId = entry.key;
      final categoryExpensesList = entry.value;
      
      if (categoryExpensesList.isNotEmpty) {
        final totalSpent = categoryExpensesList.fold(0.0, (sum, expense) => sum + expense.amount);
        final averageMonthly = totalSpent / 3; // 3 months
        final maxMonthly = categoryExpensesList.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
        
        patterns[categoryId] = SpendingPattern(
          categoryId: categoryId,
          averageMonthly: averageMonthly,
          maxMonthly: maxMonthly,
          totalSpent: totalSpent,
          transactionCount: categoryExpensesList.length,
          recommendedBudget: (averageMonthly * 1.2).clamp(0, averageMonthly * 2), // 20% buffer, max 2x average
        );
      }
    }
    
    return patterns;
  }

  /// Build category recommendation card
  Widget _buildCategoryRecommendation(
    ThemeData theme,
    Category category,
    SpendingPattern pattern,
    BudgetStore budgetStore,
  ) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final currentBudget = budgetStore.getBudgetForCategory(
      category.id, 
      _selectedMonth, 
      _selectedYear
    );
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: currentBudget != null 
            ? theme.colorScheme.primary.withOpacity(0.3)
            : theme.colorScheme.outline.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Color(category.color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  _getCategoryIcon(category.icon),
                  color: Color(category.color),
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Avg: ${currencyFormat.format(pattern.averageMonthly)} | Max: ${currencyFormat.format(pattern.maxMonthly)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              if (currentBudget != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Set',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Recommendation details
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recommended Budget',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      currencyFormat.format(pattern.recommendedBudget),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  budgetStore.setBudget(
                    category.id,
                    pattern.recommendedBudget,
                    _selectedMonth,
                    _selectedYear,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Budget set for ${category.name}'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  minimumSize: const Size(80, 32),
                ),
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Apply all budget recommendations
  void _applyAllRecommendations(BudgetStore budgetStore, Map<String, SpendingPattern> patterns) {
    int appliedCount = 0;
    for (final entry in patterns.entries) {
      budgetStore.setBudget(
        entry.key,
        entry.value.recommendedBudget,
        _selectedMonth,
        _selectedYear,
      );
      appliedCount++;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Applied $appliedCount budget recommendations'),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// Clear all budgets for current month
  void _clearAllBudgets(BudgetStore budgetStore) {
    final budgets = budgetStore.budgets.where((budget) => 
        budget.month == _selectedMonth && budget.year == _selectedYear).toList();
    
    for (final budget in budgets) {
      budgetStore.deleteBudget(budget.id);
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All budgets cleared'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  /// Get category icon
  IconData _getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'movie':
        return Icons.movie;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'receipt':
        return Icons.receipt;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'school':
        return Icons.school;
      case 'flight':
        return Icons.flight;
      case 'more_horiz':
        return Icons.more_horiz;
      default:
        return Icons.help_outline;
    }
  }
}

/// Spending pattern data class
class SpendingPattern {
  final String categoryId;
  final double averageMonthly;
  final double maxMonthly;
  final double totalSpent;
  final int transactionCount;
  final double recommendedBudget;

  SpendingPattern({
    required this.categoryId,
    required this.averageMonthly,
    required this.maxMonthly,
    required this.totalSpent,
    required this.transactionCount,
    required this.recommendedBudget,
  });
}
