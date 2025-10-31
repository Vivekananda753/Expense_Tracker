import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../stores/stores.dart';
import '../models/models.dart';

/// Enhanced budget alerts widget with comprehensive alert system
class BudgetAlertsWidget extends StatelessWidget {
  const BudgetAlertsWidget({super.key});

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
        
        // Calculate category-wise spending for current month
        final categorySpending = <String, double>{};
        final currentMonthExpenses = expenseStore.expenses.where((expense) => 
            expense.date.year == currentYear && expense.date.month == currentMonth).toList();
        
        for (final expense in currentMonthExpenses) {
          categorySpending[expense.categoryId] = 
              (categorySpending[expense.categoryId] ?? 0.0) + expense.amount;
        }
        
        // Get budget alerts
        final alerts = budgetStore.getBudgetAlerts(currentMonth, currentYear, categorySpending);
        
        if (alerts.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return Container(
          margin: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.notifications_active,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Budget Alerts (${alerts.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Alert cards
              ...alerts.map((alert) => _buildAlertCard(theme, alert, categoryStore, context)).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertCard(ThemeData theme, BudgetAlert alert, CategoryStore categoryStore, BuildContext context) {
    final category = categoryStore.categories.firstWhere(
      (cat) => cat.id == alert.categoryId,
      orElse: () => categoryStore.categories.first,
    );
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: alert.alertColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: alert.alertColor.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: alert.alertColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: alert.alertColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              alert.alertIcon,
              color: alert.alertColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Color(category.color),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      category.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${alert.utilization.toStringAsFixed(1)}%',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: alert.alertColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  alert.message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 8),
                
                // Progress bar
                LinearProgressIndicator(
                  value: alert.utilization > 100 ? 1.0 : alert.utilization / 100,
                  backgroundColor: theme.colorScheme.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(alert.alertColor),
                ),
                
                const SizedBox(height: 8),
                
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Navigate to budget settings
                          Navigator.of(context).pushNamed('/budget');
                        },
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('Adjust Budget'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: alert.alertColor,
                          side: BorderSide(color: alert.alertColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Navigate to expenses
                          Navigator.of(context).pushNamed('/expenses');
                        },
                        icon: const Icon(Icons.receipt_long, size: 16),
                        label: const Text('View Expenses'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.primary,
                          side: BorderSide(color: theme.colorScheme.primary),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
