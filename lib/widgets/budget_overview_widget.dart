import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../stores/stores.dart';
import '../../utils/currency_utils.dart';

/// Budget overview widget showing current month budget status
class BudgetOverviewWidget extends StatelessWidget {
  const BudgetOverviewWidget({super.key});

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
        
        // Get budgets for current month
        final currentBudgets = budgetStore.budgets.where((budget) => 
            budget.month == currentMonth && budget.year == currentYear).toList();
        
        if (currentBudgets.isEmpty) {
          return _buildNoBudgetsCard(theme, context);
        }
        
        // Calculate totals
        final totalBudget = budgetStore.getTotalBudgetForMonth(currentMonth, currentYear);
        final monthlyExpenses = expenseStore.getTotalExpensesForPeriod(
          DateTime(currentYear, currentMonth, 1),
          DateTime(currentYear, currentMonth + 1, 0),
        );
        
        final remaining = totalBudget - monthlyExpenses;
        final utilization = totalBudget > 0 ? (monthlyExpenses / totalBudget) * 100 : 0.0;
        
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary.withOpacity(0.1),
                theme.colorScheme.secondary.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Budget Overview',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      // Navigate to budget screen using Navigator
                      Navigator.of(context).pushNamed('/budget');
                    },
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Budget vs Spent
              Row(
                children: [
                  Expanded(
                    child: _buildBudgetItem(
                      theme,
                      'Budget',
                      CurrencyUtils.formatAmountNoDecimals(totalBudget),
                      Icons.account_balance_wallet,
                      theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildBudgetItem(
                      theme,
                      'Spent',
                      CurrencyUtils.formatAmountNoDecimals(monthlyExpenses),
                      Icons.shopping_cart,
                      theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Remaining and Utilization
              Row(
                children: [
                  Expanded(
                    child: _buildBudgetItem(
                      theme,
                      'Remaining',
                      CurrencyUtils.formatAmountNoDecimals(remaining),
                      Icons.savings,
                      remaining >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildBudgetItem(
                      theme,
                      'Used',
                      '${utilization.toStringAsFixed(1)}%',
                      Icons.trending_up,
                      utilization > 100 ? Colors.red : 
                      utilization > 80 ? Colors.orange : 
                      theme.colorScheme.tertiary,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Budget Health Score
              _buildBudgetHealthCard(theme, totalBudget, monthlyExpenses, utilization),
              
              const SizedBox(height: 16),
              
              // Progress Bar
              LinearProgressIndicator(
                value: utilization > 1.0 ? 1.0 : utilization / 100,
                backgroundColor: theme.colorScheme.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(
                  utilization > 100 ? Colors.red : 
                  utilization > 80 ? Colors.orange : 
                  theme.colorScheme.primary,
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Status Message
              if (utilization > 100)
                Text(
                  '⚠️ Over budget by ${CurrencyUtils.formatAmountNoDecimals(monthlyExpenses - totalBudget)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else if (utilization > 80)
                Text(
                  '⚠️ ${(100 - utilization).toStringAsFixed(1)}% budget remaining',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                Text(
                  '✅ On track with your budget',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoBudgetsCard(ThemeData theme, BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withOpacity(0.1),
            Colors.cyan.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.account_balance_wallet,
            size: 48,
            color: Colors.blue,
          ),
          const SizedBox(height: 16),
          Text(
            'Set Up Your Budgets',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Track your spending with monthly budgets and get insights into your financial habits.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              // Navigate to budget screen using Navigator
              Navigator.of(context).pushNamed('/budget');
            },
            icon: const Icon(Icons.add),
            label: const Text('Set Up Budgets'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetItem(ThemeData theme, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Calculate budget health score (0-100)
  double _calculateBudgetHealth(double totalBudget, double spent) {
    if (totalBudget == 0) return 0.0;
    final utilization = (spent / totalBudget) * 100;
    if (utilization <= 50) return 100.0;
    if (utilization <= 80) return 80.0;
    if (utilization <= 100) return 60.0;
    if (utilization <= 120) return 30.0;
    return 0.0;
  }

  /// Get budget health message
  String _getBudgetHealthMessage(double healthScore) {
    if (healthScore >= 80) return 'Excellent budget control!';
    if (healthScore >= 60) return 'Good budget management';
    if (healthScore >= 30) return 'Budget needs attention';
    return 'Budget exceeded - review spending';
  }

  /// Build budget health card with score and recommendations
  Widget _buildBudgetHealthCard(ThemeData theme, double totalBudget, double spent, double utilization) {
    final healthScore = _calculateBudgetHealth(totalBudget, spent);
    final healthColor = _getBudgetHealthColor(healthScore);
    final healthMessage = _getBudgetHealthMessage(healthScore);
    final remaining = totalBudget - spent;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: healthColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: healthColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics,
                color: healthColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Budget Health Score',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: healthColor,
                      ),
                    ),
                    Text(
                      healthMessage,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${healthScore.toInt()}/100',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: healthColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Health score progress bar
          LinearProgressIndicator(
            value: healthScore / 100,
            backgroundColor: theme.colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(healthColor),
          ),
          
          const SizedBox(height: 8),
          
          // Budget recommendations
          if (totalBudget > 0) ...[
            Text(
              _getBudgetRecommendation(utilization, remaining),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.8),
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ] else ...[
            Text(
              'Set up your monthly budgets to track spending and get personalized recommendations.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.8),
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  /// Get budget recommendation based on utilization
  String _getBudgetRecommendation(double utilization, double remaining) {
    if (utilization <= 50) {
      return 'Great job! You\'re well under budget. Consider saving the extra money.';
    } else if (utilization <= 80) {
      return 'Good progress! You\'re on track with your budget.';
    } else if (utilization <= 100) {
      return 'Approaching budget limit. Monitor your spending closely.';
    } else if (utilization <= 120) {
      return 'Budget exceeded! Review your expenses and consider adjusting your budget.';
    } else {
      return 'Significantly over budget! Immediate action needed to control spending.';
    }
  }

  /// Get budget health color based on score
  Color _getBudgetHealthColor(double healthScore) {
    if (healthScore >= 80) return Colors.green;
    if (healthScore >= 60) return Colors.orange;
    return Colors.red;
  }
}