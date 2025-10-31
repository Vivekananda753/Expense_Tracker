import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../stores/stores.dart';
import '../models/models.dart';

/// Budget insights widget showing detailed calculations and trends
class BudgetInsightsWidget extends StatelessWidget {
  const BudgetInsightsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Observer(
      builder: (context) {
        final expenseStore = Provider.of<ExpenseStore>(context);
        final budgetStore = Provider.of<BudgetStore>(context);
        final categoryStore = Provider.of<CategoryStore>(context);
        
        final now = DateTime.now();
        final currentMonth = now.month;
        final currentYear = now.year;
        
        // Get current month data
        final currentMonthExpenses = expenseStore.expenses.where((expense) => 
            expense.date.year == currentYear && expense.date.month == currentMonth).toList();
        
        final currentBudgets = budgetStore.budgets.where((budget) => 
            budget.month == currentMonth && budget.year == currentYear).toList();
        
        if (currentBudgets.isEmpty) {
          return const SizedBox.shrink();
        }
        
        // Calculate insights
        final insights = _calculateBudgetInsights(
          currentMonthExpenses, 
          currentBudgets, 
          categoryStore
        );
        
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
                      Icons.insights,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Budget Insights & Calculations',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Key metrics
                _buildKeyMetrics(theme, insights),
                
                const SizedBox(height: 16),
                
                // Category breakdown
                _buildCategoryBreakdown(theme, insights),
                
                const SizedBox(height: 16),
                
                // Spending trends
                _buildSpendingTrends(theme, insights),
                
                const SizedBox(height: 16),
                
                // Recommendations
                _buildRecommendations(theme, insights),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Calculate comprehensive budget insights
  BudgetInsights _calculateBudgetInsights(
    List<Expense> expenses,
    List<Budget> budgets,
    CategoryStore categoryStore,
  ) {
    final totalBudget = budgets.fold(0.0, (sum, budget) => sum + budget.amount);
    final totalSpent = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
    final remaining = totalBudget - totalSpent;
    final utilization = totalBudget > 0 ? (totalSpent / totalBudget) * 100 : 0.0;
    
    // Calculate category-wise insights
    final categoryInsights = <String, CategoryInsight>{};
    
    for (final budget in budgets) {
      final categoryExpenses = expenses.where((expense) => 
          expense.categoryId == budget.categoryId).toList();
      final categorySpent = categoryExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
      final categoryUtilization = budget.amount > 0 ? (categorySpent / budget.amount) * 100 : 0.0;
      final categoryRemaining = budget.amount - categorySpent;
      
      categoryInsights[budget.categoryId] = CategoryInsight(
        categoryId: budget.categoryId,
        budget: budget.amount,
        spent: categorySpent,
        remaining: categoryRemaining,
        utilization: categoryUtilization,
        transactionCount: categoryExpenses.length,
        averageTransaction: categoryExpenses.isNotEmpty ? categorySpent / categoryExpenses.length : 0.0,
      );
    }
    
    // Calculate daily spending rate
    final daysInMonth = DateTime(DateTime.now().year, DateTime.now().month + 1, 0).day;
    final daysPassed = DateTime.now().day;
    final dailySpendingRate = daysPassed > 0 ? totalSpent / daysPassed : 0.0;
    final projectedMonthlySpending = dailySpendingRate * daysInMonth;
    
    // Calculate budget health score
    final budgetHealthScore = _calculateBudgetHealthScore(utilization, remaining);
    
    return BudgetInsights(
      totalBudget: totalBudget,
      totalSpent: totalSpent,
      remaining: remaining,
      utilization: utilization,
      dailySpendingRate: dailySpendingRate,
      projectedMonthlySpending: projectedMonthlySpending,
      budgetHealthScore: budgetHealthScore,
      categoryInsights: categoryInsights,
    );
  }

  /// Calculate budget health score (0-100)
  double _calculateBudgetHealthScore(double utilization, double remaining) {
    if (utilization <= 50) return 100.0;
    if (utilization <= 70) return 85.0;
    if (utilization <= 85) return 70.0;
    if (utilization <= 100) return 50.0;
    if (utilization <= 120) return 25.0;
    return 0.0;
  }

  /// Build key metrics section
  Widget _buildKeyMetrics(ThemeData theme, BudgetInsights insights) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Metrics',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                theme,
                'Daily Spending',
                currencyFormat.format(insights.dailySpendingRate),
                Icons.trending_up,
                theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                theme,
                'Projected Total',
                currencyFormat.format(insights.projectedMonthlySpending),
                Icons.analytics,
                insights.projectedMonthlySpending > insights.totalBudget ? Colors.red : Colors.green,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                theme,
                'Health Score',
                '${insights.budgetHealthScore.toInt()}/100',
                Icons.favorite,
                _getHealthScoreColor(insights.budgetHealthScore),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                theme,
                'Days Left',
                '${DateTime(DateTime.now().year, DateTime.now().month + 1, 0).day - DateTime.now().day}',
                Icons.calendar_today,
                theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build category breakdown section
  Widget _buildCategoryBreakdown(ThemeData theme, BudgetInsights insights) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category Breakdown',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        ...insights.categoryInsights.values.map((insight) {
          return _buildCategoryInsightCard(theme, insight);
        }).toList(),
      ],
    );
  }

  /// Build spending trends section
  Widget _buildSpendingTrends(ThemeData theme, BudgetInsights insights) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending Trends',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Current Spending Rate'),
                  Text(
                    currencyFormat.format(insights.dailySpendingRate),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Projected Monthly Total'),
                  Text(
                    currencyFormat.format(insights.projectedMonthlySpending),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: insights.projectedMonthlySpending > insights.totalBudget ? Colors.red : Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Budget vs Projected'),
                  Text(
                    currencyFormat.format(insights.totalBudget - insights.projectedMonthlySpending),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: insights.projectedMonthlySpending > insights.totalBudget ? Colors.red : Colors.green,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build recommendations section
  Widget _buildRecommendations(ThemeData theme, BudgetInsights insights) {
    final recommendations = _generateRecommendations(insights);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recommendations',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        
        ...recommendations.map((recommendation) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: recommendation.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: recommendation.color.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  recommendation.icon,
                  color: recommendation.color,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    recommendation.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  /// Generate recommendations based on insights
  List<BudgetRecommendation> _generateRecommendations(BudgetInsights insights) {
    final recommendations = <BudgetRecommendation>[];
    
    if (insights.utilization > 100) {
      recommendations.add(BudgetRecommendation(
        message: 'You\'re over budget! Consider reducing spending or adjusting your budget.',
        icon: Icons.warning,
        color: Colors.red,
      ));
    } else if (insights.utilization > 80) {
      recommendations.add(BudgetRecommendation(
        message: 'You\'re approaching your budget limit. Monitor your spending closely.',
        icon: Icons.info,
        color: Colors.orange,
      ));
    }
    
    if (insights.projectedMonthlySpending > insights.totalBudget) {
      recommendations.add(BudgetRecommendation(
        message: 'At current spending rate, you\'ll exceed your monthly budget.',
        icon: Icons.trending_up,
        color: Colors.red,
      ));
    }
    
    if (insights.budgetHealthScore >= 80) {
      recommendations.add(BudgetRecommendation(
        message: 'Excellent budget management! Keep up the good work.',
        icon: Icons.thumb_up,
        color: Colors.green,
      ));
    }
    
    // Find category with highest utilization
    final highestUtilization = insights.categoryInsights.values
        .where((insight) => insight.utilization > 100)
        .fold<CategoryInsight?>(null, (prev, current) => 
            prev == null || current.utilization > prev.utilization ? current : prev);
    
    if (highestUtilization != null) {
      recommendations.add(BudgetRecommendation(
        message: 'Focus on reducing ${highestUtilization.categoryId} spending - it\'s over budget.',
        icon: Icons.category,
        color: Colors.orange,
      ));
    }
    
    return recommendations;
  }

  /// Build metric card
  Widget _buildMetricCard(ThemeData theme, String title, String value, IconData icon, Color color) {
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
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Build category insight card
  Widget _buildCategoryInsightCard(ThemeData theme, CategoryInsight insight) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: insight.utilization > 100 ? Colors.red : 
                 insight.utilization > 80 ? Colors.orange : 
                 theme.colorScheme.outline.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                insight.categoryId,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${insight.utilization.toStringAsFixed(1)}%',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: insight.utilization > 100 ? Colors.red : 
                         insight.utilization > 80 ? Colors.orange : Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Spent: ${currencyFormat.format(insight.spent)}',
                style: theme.textTheme.bodySmall,
              ),
              if (insight.budget > 0)
                Text(
                  'Budget: ${currencyFormat.format(insight.budget)}',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          if (insight.budget > 0) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: insight.utilization > 100 ? 1.0 : insight.utilization / 100,
              backgroundColor: theme.colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                insight.utilization > 100 ? Colors.red : 
                insight.utilization > 80 ? Colors.orange : 
                theme.colorScheme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Get health score color
  Color _getHealthScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }
}

/// Budget insights data class
class BudgetInsights {
  final double totalBudget;
  final double totalSpent;
  final double remaining;
  final double utilization;
  final double dailySpendingRate;
  final double projectedMonthlySpending;
  final double budgetHealthScore;
  final Map<String, CategoryInsight> categoryInsights;

  BudgetInsights({
    required this.totalBudget,
    required this.totalSpent,
    required this.remaining,
    required this.utilization,
    required this.dailySpendingRate,
    required this.projectedMonthlySpending,
    required this.budgetHealthScore,
    required this.categoryInsights,
  });
}

/// Category insight data class
class CategoryInsight {
  final String categoryId;
  final double budget;
  final double spent;
  final double remaining;
  final double utilization;
  final int transactionCount;
  final double averageTransaction;

  CategoryInsight({
    required this.categoryId,
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.utilization,
    required this.transactionCount,
    required this.averageTransaction,
  });
}

/// Budget recommendation data class
class BudgetRecommendation {
  final String message;
  final IconData icon;
  final Color color;

  BudgetRecommendation({
    required this.message,
    required this.icon,
    required this.color,
  });
}
