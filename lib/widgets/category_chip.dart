import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/currency_utils.dart';

/// Custom category chip widget for displaying and selecting categories
/// Provides consistent styling and selection states
class CategoryChip extends StatelessWidget {
  final Category category;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool showIcon;
  final bool showAmount;
  final double? amount;

  const CategoryChip({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
    this.showIcon = true,
    this.showAmount = false,
    this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryColor = Color(category.color);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected 
              ? categoryColor.withOpacity(0.2)
              : theme.colorScheme.surface,
          border: Border.all(
            color: isSelected 
                ? categoryColor
                : theme.colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: categoryColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showIcon) ...[
              Icon(
                _getCategoryIcon(),
                size: 20,
                color: isSelected ? categoryColor : theme.colorScheme.onSurface,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              category.name,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isSelected ? categoryColor : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            if (showAmount && amount != null) ...[
              const SizedBox(width: 8),
              Text(
                '${CurrencyUtils.currencySymbol}${amount!.toStringAsFixed(2)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected ? categoryColor : theme.colorScheme.onSurface.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon() {
    // Map common icon names to Flutter icons
    switch (category.icon) {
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

/// Category selection widget for choosing from available categories
class CategorySelector extends StatelessWidget {
  final List<Category> categories;
  final String? selectedCategoryId;
  final Function(String) onCategorySelected;
  final bool showAmounts;
  final Map<String, double>? categoryAmounts;

  const CategorySelector({
    super.key,
    required this.categories,
    this.selectedCategoryId,
    required this.onCategorySelected,
    this.showAmounts = false,
    this.categoryAmounts,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((category) {
        final isSelected = selectedCategoryId == category.id;
        final amount = showAmounts ? (categoryAmounts?[category.id]) : null;
        
        return CategoryChip(
          category: category,
          isSelected: isSelected,
          showAmount: showAmounts,
          amount: amount,
          onTap: () => onCategorySelected(category.id),
        );
      }).toList(),
    );
  }
}