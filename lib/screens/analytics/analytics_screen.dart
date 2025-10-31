import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../stores/stores.dart';
import '../../widgets/budget_insights_widget.dart';
import '../../widgets/budget_calculation_widget.dart';
import '../../utils/currency_utils.dart';
import '../../models/models.dart';

/// Analytics screen with charts and spending insights
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedTimeRange = 0; // 0: This Month, 1: Last 3 Months, 2: Last 6 Months, 3: This Year

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          PopupMenuButton<int>(
            onSelected: (value) {
              setState(() {
                _selectedTimeRange = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 0,
                child: Text('This Month'),
              ),
              const PopupMenuItem(
                value: 1,
                child: Text('Last 3 Months'),
              ),
              const PopupMenuItem(
                value: 2,
                child: Text('Last 6 Months'),
              ),
              const PopupMenuItem(
                value: 3,
                child: Text('This Year'),
              ),
            ],
          ),
        ],
      ),
      body: Observer(
        builder: (context) {
          final expenseStore = Provider.of<ExpenseStore>(context);
          final categoryStore = Provider.of<CategoryStore>(context);
          final budgetStore = Provider.of<BudgetStore>(context);
          
          if (expenseStore.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final filteredExpenses = _getFilteredExpenses(expenseStore.expenses);
          final categoryTotals = _calculateCategoryTotals(filteredExpenses);
          final monthlyData = _calculateMonthlyData(filteredExpenses);
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Enhanced Summary Cards with better visual hierarchy
                _buildSummarySection(theme, filteredExpenses),
                
                const SizedBox(height: 24),
                
                // Budget vs Actual Chart with title
                _buildSectionHeader(theme, 'Budget vs Actual'),
                _buildBudgetVsActualChart(theme, categoryTotals, categoryStore, budgetStore),
                
                const SizedBox(height: 24),
                
                // Category Breakdown Chart with title
                _buildSectionHeader(theme, 'Spending by Category'),
                _buildCategoryChart(theme, categoryTotals, categoryStore),
                
                const SizedBox(height: 24),
                
                // Monthly Trend Chart with title
                _buildSectionHeader(theme, 'Monthly Spending Trend'),
                _buildMonthlyTrendChart(theme, monthlyData),
                
                const SizedBox(height: 24),
                
                // Top Categories List with title
                _buildSectionHeader(theme, 'Top Spending Categories'),
                _buildTopCategoriesList(theme, categoryTotals, categoryStore),
                
                const SizedBox(height: 24),
                
                // Budget Calculation Widget
                _buildSectionHeader(theme, 'Budget Calculation'),
                const BudgetCalculationWidget(),
                
                const SizedBox(height: 24),
                
                // Budget Insights Widget
                _buildSectionHeader(theme, 'Budget Insights'),
                const BudgetInsightsWidget(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummarySection(ThemeData theme, List<Expense> expenses) {
    final totalAmount = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
    final averageAmount = expenses.isNotEmpty ? totalAmount / expenses.length : 0.0;
    
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Financial Overview',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    theme,
                    'Total Spent',
                    CurrencyUtils.formatAmount(totalAmount),
                    Icons.account_balance_wallet,
                    theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    theme,
                    'Average',
                    CurrencyUtils.formatAmount(averageAmount),
                    Icons.trending_up,
                    theme.colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    theme,
                    'Transactions',
                    '${expenses.length}',
                    Icons.receipt_long,
                    theme.colorScheme.tertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 3,
          width: 60,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSummaryCard(ThemeData theme, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 4),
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

  Widget _buildBudgetVsActualChart(ThemeData theme, Map<String, double> categoryTotals, CategoryStore categoryStore, BudgetStore budgetStore) {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;
    
    // Get categories that have budgets set
    final categoriesWithBudgets = categoryStore.categories.where((category) {
      final budget = budgetStore.getBudgetForCategory(category.id, currentMonth, currentYear);
      return budget != null && budget.amount > 0;
    }).toList();
    
    if (categoriesWithBudgets.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.info_outline,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'No budgets set yet',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Set budgets in the Budget section to see comparison charts',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Navigate to budget screen
                  Navigator.of(context).pushNamed('/budget');
                },
                child: const Text('Set Budgets'),
              ),
            ],
          ),
        ),
      );
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Budget vs Actual (This Month)',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: _getBudgetVsActualBarGroups(categoriesWithBudgets, categoryTotals, budgetStore, currentMonth, currentYear),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Text(
                          CurrencyUtils.formatAmountCompact(value),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < categoriesWithBudgets.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                categoriesWithBudgets[index].name,
                                style: theme.textTheme.bodySmall,
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final category = categoriesWithBudgets[groupIndex];
                        final budget = budgetStore.getBudgetForCategory(category.id, currentMonth, currentYear);
                        final spent = categoryTotals[category.id] ?? 0.0;
                        
                        return BarTooltipItem(
                          '${category.name}\n'
                          'Budget: ${CurrencyUtils.formatAmount(budget?.amount ?? 0.0)}\n'
                          'Spent: ${CurrencyUtils.formatAmount(spent)}',
                          theme.textTheme.bodyMedium!,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _getBudgetVsActualBarGroups(
    List<Category> categories,
    Map<String, double> categoryTotals,
    BudgetStore budgetStore,
    int month,
    int year,
  ) {
    return categories.asMap().entries.map((entry) {
      final index = entry.key;
      final category = entry.value;
      final budget = budgetStore.getBudgetForCategory(category.id, month, year);
      final spent = categoryTotals[category.id] ?? 0.0;
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: budget?.amount ?? 0.0,
            color: Colors.blue.withOpacity(0.6),
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
            rodStackItems: [
              BarChartRodStackItem(
                0,
                budget?.amount ?? 0.0,
                Colors.blue.withOpacity(0.6),
              ),
            ],
          ),
          BarChartRodData(
            toY: spent,
            color: Colors.orange.withOpacity(0.6),
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
            rodStackItems: [
              BarChartRodStackItem(
                0,
                spent,
                Colors.orange.withOpacity(0.6),
              ),
            ],
          ),
        ],
      );
    }).toList();
  }

  Widget _buildCategoryChart(ThemeData theme, Map<String, double> categoryTotals, CategoryStore categoryStore) {
    if (categoryTotals.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.pie_chart_outline,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'No spending data',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add expenses to see category breakdown',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spending by Category',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sections: _getCategoryPieSections(categoryTotals, categoryStore, theme),
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      // Handle touch events if needed
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _getCategoryPieSections(Map<String, double> categoryTotals, CategoryStore categoryStore, ThemeData theme) {
    final total = categoryTotals.values.fold(0.0, (a, b) => a + b);
    final sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedEntries.asMap().entries.take(5).map((entry) {
      final index = entry.key;
      final mapEntry = entry.value;
      final category = categoryStore.getCategoryById(mapEntry.key);
      final percentage = total > 0 ? (mapEntry.value / total * 100) : 0;
      
      return PieChartSectionData(
        color: Color(category?.color ?? 0xFF607D8B),
        value: mapEntry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 50,
        titleStyle: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
        ),
      );
    }).toList();
  }

  Widget _buildMonthlyTrendChart(ThemeData theme, Map<DateTime, double> monthlyData) {
    if (monthlyData.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.show_chart,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'No monthly data',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add expenses over multiple months to see trends',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly Spending Trend',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: monthlyData.entries.map((entry) {
                        final index = monthlyData.keys.toList().indexOf(entry.key);
                        return FlSpot(index.toDouble(), entry.value);
                      }).toList(),
                      isCurved: true,
                      color: theme.colorScheme.primary,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: theme.colorScheme.primary.withOpacity(0.3)),
                    ),
                  ],
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Text(
                          CurrencyUtils.formatAmountCompact(value),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          final dates = monthlyData.keys.toList();
                          if (index >= 0 && index < dates.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('MMM').format(dates[index]),
                                style: theme.textTheme.bodySmall,
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((touchedSpot) {
                          final dates = monthlyData.keys.toList();
                          final index = touchedSpot.x.toInt();
                          if (index >= 0 && index < dates.length) {
                            final date = dates[index];
                            final value = touchedSpot.y;
                            return LineTooltipItem(
                              '${DateFormat('MMM yyyy').format(date)}\n${CurrencyUtils.formatAmount(value)}',
                              theme.textTheme.bodyMedium!,
                            );
                          }
                          return LineTooltipItem('', theme.textTheme.bodyMedium!);
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCategoriesList(ThemeData theme, Map<String, double> categoryTotals, CategoryStore categoryStore) {
    if (categoryTotals.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.format_list_bulleted,
                size: 48,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'No category data',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add expenses with categories to see rankings',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    final sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Spending Categories',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...sortedEntries.asMap().entries.take(5).map((entry) {
              final index = entry.key;
              final mapEntry = entry.value;
              final category = categoryStore.getCategoryById(mapEntry.key);
              final total = categoryTotals.values.fold(0.0, (a, b) => a + b);
              final percentage = total > 0 ? (mapEntry.value / total * 100) : 0;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Color(category?.color ?? 0xFF607D8B).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        _getCategoryIcon(category?.icon ?? ''),
                        size: 16,
                        color: Color(category?.color ?? 0xFF607D8B),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category?.name ?? 'Unknown',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '${percentage.toStringAsFixed(1)}% of total',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyUtils.formatAmount(mapEntry.value),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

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

  List<Expense> _getFilteredExpenses(List<Expense> expenses) {
    final now = DateTime.now();
    
    switch (_selectedTimeRange) {
      case 0: // This Month
        return expenses.where((expense) => 
          expense.date.month == now.month && expense.date.year == now.year
        ).toList();
        
      case 1: // Last 3 Months
        final threeMonthsAgo = DateTime(now.year, now.month - 2, 1);
        return expenses.where((expense) => 
          expense.date.isAfter(threeMonthsAgo.subtract(const Duration(days: 1))) &&
          expense.date.isBefore(now.add(const Duration(days: 1)))
        ).toList();
        
      case 2: // Last 6 Months
        final sixMonthsAgo = DateTime(now.year, now.month - 5, 1);
        return expenses.where((expense) => 
          expense.date.isAfter(sixMonthsAgo.subtract(const Duration(days: 1))) &&
          expense.date.isBefore(now.add(const Duration(days: 1)))
        ).toList();
        
      case 3: // This Year
        return expenses.where((expense) => expense.date.year == now.year).toList();
        
      default:
        return expenses;
    }
  }

  Map<String, double> _calculateCategoryTotals(List<Expense> expenses) {
    final Map<String, double> categoryTotals = {};
    
    for (final expense in expenses) {
      categoryTotals[expense.categoryId] = 
          (categoryTotals[expense.categoryId] ?? 0.0) + expense.amount;
    }
    
    return categoryTotals;
  }

  Map<DateTime, double> _calculateMonthlyData(List<Expense> expenses) {
    final Map<DateTime, double> monthlyData = {};
    
    for (final expense in expenses) {
      final monthKey = DateTime(expense.date.year, expense.date.month, 1);
      monthlyData[monthKey] = (monthlyData[monthKey] ?? 0.0) + expense.amount;
    }
    
    // Sort by date
    final sortedEntries = monthlyData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    
    return Map.fromEntries(sortedEntries);
  }
}