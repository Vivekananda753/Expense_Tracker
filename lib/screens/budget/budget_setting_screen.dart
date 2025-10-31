import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:async'; // Add this import for Timer
import '../../stores/stores.dart';
import '../../widgets/budget_calculator_widget.dart';
import '../../widgets/custom_text_field.dart';
import '../../models/models.dart';

/// Budget setting screen for managing monthly budgets by category
class BudgetSettingScreen extends StatefulWidget {
  const BudgetSettingScreen({super.key});

  @override
  State<BudgetSettingScreen> createState() => _BudgetSettingScreenState();
}

class _BudgetSettingScreenState extends State<BudgetSettingScreen> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  
  // Add maps to store text editing controllers for each category
  final Map<String, TextEditingController> _controllers = {};
  // Add maps to store timers for debouncing
  final Map<String, Timer?> _timers = {};

  @override
  void initState() {
    super.initState();
  }
  
  @override
  void dispose() {
    // Dispose all timers
    _timers.values.forEach((timer) => timer?.cancel());
    // Dispose all controllers
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Management'),
        actions: [
          IconButton(
            onPressed: () {
              _showBudgetTipsDialog(context);
            },
            icon: const Icon(Icons.help_outline),
            tooltip: 'Budget Tips',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear_all') {
                _showClearAllBudgetsDialog();
              } else if (value == 'copy_previous') {
                _copyPreviousMonthBudgets();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'copy_previous',
                child: Row(
                  children: [
                    Icon(Icons.copy, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Copy Previous Month'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_all',
                child: Row(
                  children: [
                    Icon(Icons.clear_all, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Clear All Budgets', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Observer(
        builder: (context) {
          final categoryStore = Provider.of<CategoryStore>(context);
          final budgetStore = Provider.of<BudgetStore>(context);
          final expenseStore = Provider.of<ExpenseStore>(context);
          
          if (categoryStore.isLoading || budgetStore.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Month/Year Selector
                _buildMonthYearSelector(theme),
                
                const SizedBox(height: 24),
                
                // Budget Summary
                _buildBudgetSummary(theme, budgetStore, expenseStore),
                
                const SizedBox(height: 24),
                
                // Smart Budget Calculator
                const BudgetCalculatorWidget(),
                
                const SizedBox(height: 24),
                
                // Categories List with Budget Inputs
                _buildCategoriesBudgetList(theme, categoryStore, budgetStore, expenseStore),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthYearSelector(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Month & Year',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedMonth,
                    decoration: const InputDecoration(
                      labelText: 'Month',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(12, (index) {
                      final month = index + 1;
                      return DropdownMenuItem(
                        value: month,
                        child: Text(DateFormat('MMMM').format(DateTime(2024, month))),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedMonth = value;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedYear,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(5, (index) {
                      final year = DateTime.now().year - 2 + index;
                      return DropdownMenuItem(
                        value: year,
                        child: Text(year.toString()),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedYear = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetSummary(ThemeData theme, BudgetStore budgetStore, ExpenseStore expenseStore) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    final totalBudget = budgetStore.getTotalBudgetForMonth(_selectedMonth, _selectedYear);
    final monthlyExpenses = expenseStore.getTotalExpensesForPeriod(
      DateTime(_selectedYear, _selectedMonth, 1),
      DateTime(_selectedYear, _selectedMonth + 1, 0),
    );
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Budget Summary',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    theme,
                    'Total Budget',
                    currencyFormat.format(totalBudget),
                    Icons.account_balance_wallet,
                    theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryItem(
                    theme,
                    'Spent',
                    currencyFormat.format(monthlyExpenses),
                    Icons.shopping_cart,
                    monthlyExpenses > totalBudget ? Colors.red : theme.colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryItem(
                    theme,
                    'Remaining',
                    currencyFormat.format(totalBudget - monthlyExpenses),
                    Icons.savings,
                    (totalBudget - monthlyExpenses) < 0 ? Colors.red : theme.colorScheme.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: totalBudget > 0 ? (monthlyExpenses / totalBudget).clamp(0.0, 1.0) : 0.0,
              backgroundColor: theme.colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                monthlyExpenses > totalBudget ? Colors.red : theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${totalBudget > 0 ? ((monthlyExpenses / totalBudget) * 100).toStringAsFixed(1) : '0.0'}% of budget used',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(ThemeData theme, String title, String value, IconData icon, Color color) {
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

  Widget _buildCategoriesBudgetList(ThemeData theme, CategoryStore categoryStore, BudgetStore budgetStore, ExpenseStore expenseStore) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category Budgets',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...categoryStore.categories.map((category) {
          final budget = budgetStore.getBudgetForCategory(category.id, _selectedMonth, _selectedYear);
          final expenses = expenseStore.getExpensesForCategory(category.id)
              .where((expense) => 
                  expense.date.year == _selectedYear && 
                  expense.date.month == _selectedMonth)
              .toList();
          final spentAmount = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
          
          return _buildCategoryBudgetCard(
            theme,
            category,
            budget,
            spentAmount,
            budgetStore,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildCategoryBudgetCard(ThemeData theme, Category category, Budget? budget, double spentAmount, BudgetStore budgetStore) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    final currentBudget = budget?.amount ?? 0.0;
    final utilization = currentBudget > 0 ? (spentAmount / currentBudget) * 100 : 0.0;
    final remaining = currentBudget - spentAmount;
    
    // Initialize controller if not exists
    if (!_controllers.containsKey(category.id)) {
      _controllers[category.id] = TextEditingController(
        text: currentBudget > 0 ? currentBudget.toStringAsFixed(2) : '',
      );
    } else {
      // Update controller text if needed
      final currentText = _controllers[category.id]!.text;
      final expectedText = currentBudget > 0 ? currentBudget.toStringAsFixed(2) : '';
      if (currentText != expectedText) {
        _controllers[category.id]!.text = expectedText;
      }
    }
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Color(category.color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getCategoryIcon(category.icon),
                    color: Color(category.color),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Spent: ${currencyFormat.format(spentAmount)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                if (currentBudget > 0) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        currencyFormat.format(currentBudget),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        '${utilization.toStringAsFixed(1)}% used',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: utilization > 100 ? Colors.red : 
                                 utilization > 80 ? Colors.orange : 
                                 theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            
            if (currentBudget > 0) ...[
              const SizedBox(height: 12),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Remaining: ${currencyFormat.format(remaining)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: remaining < 0 ? Colors.red : 
                             remaining < currentBudget * 0.2 ? Colors.orange :
                             theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  if (utilization > 100)
                    Text(
                      'Over budget!',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ],
            
            const SizedBox(height: 12),
            
            // Budget Input with Suggestions
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Monthly Budget',
                    hint: '0.00',
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.attach_money),
                    controller: _controllers[category.id],
                    // Use onChanged with debouncing to prevent buffering
                    onChanged: (value) {
                      // Cancel previous timer if exists
                      _timers[category.id]?.cancel();
                      
                      // Create new timer with 500ms delay
                      _timers[category.id] = Timer(const Duration(milliseconds: 500), () {
                        final amount = double.tryParse(value ?? '0') ?? 0.0;
                        if (amount > 0) {
                          // Use setState to trigger rebuild and show loading indicator
                          setState(() {
                            budgetStore.setBudget(category.id, amount, _selectedMonth, _selectedYear);
                          });
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<double>(
                  onSelected: (value) {
                    // Cancel any pending timer for this category
                    _timers[category.id]?.cancel();
                    
                    // Set budget immediately for popup menu selections
                    budgetStore.setBudget(category.id, value, _selectedMonth, _selectedYear);
                    
                    // Update the controller text
                    _controllers[category.id]?.text = value.toStringAsFixed(2);
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: spentAmount * 1.2,
                      child: Text('120% of spent (₹${NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(spentAmount * 1.2)})'),
                    ),
                    PopupMenuItem(
                      value: spentAmount * 1.5,
                      child: Text('150% of spent (₹${NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(spentAmount * 1.5)})'),
                    ),
                    PopupMenuItem(
                      value: spentAmount * 2.0,
                      child: Text('200% of spent (₹${NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(spentAmount * 2.0)})'),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.lightbulb_outline,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    // Cancel any pending timer for this category
                    _timers[category.id]?.cancel();
                    
                    budgetStore.deleteBudget(budget?.id ?? '');
                    
                    // Clear the controller text
                    _controllers[category.id]?.clear();
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                  tooltip: 'Remove Budget',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showBudgetTipsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lightbulb_outline, color: Colors.amber),
            SizedBox(width: 8),
            Text('Budget Tips'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '💡 Smart Budgeting Tips:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Start with your essential categories (Food, Transport, Bills)'),
              Text('• Use the 50/30/20 rule: 50% needs, 30% wants, 20% savings'),
              Text('• Review your past expenses to set realistic budgets'),
              Text('• Set budgets slightly higher than your average spending'),
              Text('• Use the "Copy Previous Month" feature for consistency'),
              SizedBox(height: 16),
              Text(
                '📊 Budget Tracking:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Green progress bars = Under budget ✅'),
              Text('• Orange progress bars = 80%+ used ⚠️'),
              Text('• Red progress bars = Over budget ❌'),
              Text('• Check the Analytics tab for detailed insights'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  void _copyPreviousMonthBudgets() {
    final budgetStore = Provider.of<BudgetStore>(context, listen: false);
    final previousMonth = _selectedMonth == 1 ? 12 : _selectedMonth - 1;
    final previousYear = _selectedMonth == 1 ? _selectedYear - 1 : _selectedYear;
    
    // Get budgets from previous month
    final previousBudgets = budgetStore.budgets.where((budget) => 
        budget.month == previousMonth && budget.year == previousYear).toList();
    
    if (previousBudgets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No budgets found for the previous month'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    // Copy budgets to current month
    for (final budget in previousBudgets) {
      budgetStore.setBudget(
        budget.categoryId,
        budget.amount,
        _selectedMonth,
        _selectedYear,
      );
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${previousBudgets.length} budgets from ${DateFormat('MMMM yyyy').format(DateTime(previousYear, previousMonth))}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showClearAllBudgetsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Budgets'),
        content: Text('Are you sure you want to clear all budgets for ${DateFormat('MMMM yyyy').format(DateTime(_selectedYear, _selectedMonth))}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Clear all budgets for the selected month/year
              final budgetStore = Provider.of<BudgetStore>(context, listen: false);
              final budgets = budgetStore.budgets.where((budget) => 
                  budget.month == _selectedMonth && budget.year == _selectedYear).toList();
              
              for (final budget in budgets) {
                budgetStore.deleteBudget(budget.id);
              }
              
              // Clear all controllers
              _controllers.values.forEach((controller) => controller.clear());
            },
            child: const Text('Clear All'),
          ),
        ],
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
}