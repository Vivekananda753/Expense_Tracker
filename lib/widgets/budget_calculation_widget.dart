import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../stores/stores.dart';

/// Widget showing budget calculations and expense tracking
class BudgetCalculationWidget extends StatelessWidget {
  const BudgetCalculationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Observer(
      builder: (context) {
        final budgetStore = Provider.of<BudgetStore>(context);
        final expenseStore = Provider.of<ExpenseStore>(context);
        final categoryStore = Provider.of<CategoryStore>(context);
        
        final now = DateTime.now();
        final currentMonth = now.month;
        final currentYear = now.year;
        
        // Get current month expenses
        final currentMonthExpenses = expenseStore.expenses.where((expense) => 
            expense.date.year == currentYear && expense.date.month == currentMonth).toList();
        
        // Calculate category-wise spending
        final categorySpending = <String, double>{};
        for (final expense in currentMonthExpenses) {
          categorySpending[expense.categoryId] = 
              (categorySpending[expense.categoryId] ?? 0.0) + expense.amount;
        }
        
        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Budget vs Expenses Calculation',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Calculation explanation
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How Budget Calculation Works:',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '1. Set monthly budgets for each category\n'
                        '2. Track expenses as you spend\n'
                        '3. Compare actual spending vs budget\n'
                        '4. Get alerts when approaching limits',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Current month summary
                Text(
                  'Current Month (${DateFormat('MMMM yyyy').format(now)}):',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Category breakdown
                ...categorySpending.entries.map((entry) {
                  final categoryId = entry.key;
                  final spent = entry.value;
                  final budget = budgetStore.getBudgetForCategory(categoryId, currentMonth, currentYear);
                  final category = categoryStore.categories.firstWhere(
                    (cat) => cat.id == categoryId,
                    orElse: () => categoryStore.categories.first,
                  );
                  
                  return _buildCategoryCalculation(
                    theme,
                    category.name,
                    spent,
                    budget?.amount ?? 0.0,
                    budget != null,
                  );
                }).toList(),
                
                if (categorySpending.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long,
                            size: 48,
                            color: theme.colorScheme.onSurface.withOpacity(0.3),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No expenses this month',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryCalculation(ThemeData theme, String categoryName, double spent, double budget, bool hasBudget) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final utilization = budget > 0 ? (spent / budget) * 100 : 0.0;
    final remaining = budget - spent;
    
    Color statusColor;
    String statusText;
    
    if (!hasBudget) {
      statusColor = theme.colorScheme.onSurface.withOpacity(0.5);
      statusText = 'No budget set';
    } else if (spent > budget) {
      statusColor = Colors.red;
      statusText = 'Over budget';
    } else if (utilization > 80) {
      statusColor = Colors.orange;
      statusText = 'Near limit';
    } else {
      statusColor = Colors.green;
      statusText = 'On track';
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoryName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Spent: ${currencyFormat.format(spent)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (hasBudget) ...[
                      const Text(' • '),
                      Text(
                        'Budget: ${currencyFormat.format(budget)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                statusText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (hasBudget && budget > 0)
                Text(
                  '${utilization.toStringAsFixed(1)}% used',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
