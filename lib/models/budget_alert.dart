import 'package:flutter/material.dart';

/// Budget alert model for tracking budget warnings and exceeded limits
class BudgetAlert {
  final String id;
  final String categoryId;
  final BudgetAlertType type;
  final String message;
  final double amount;
  final double utilization;
  final DateTime createdAt;

  BudgetAlert({
    required this.id,
    required this.categoryId,
    required this.type,
    required this.message,
    required this.amount,
    required this.utilization,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

/// Types of budget alerts
enum BudgetAlertType {
  warning,    // 80%+ utilization
  exceeded,   // 100%+ utilization
  critical,   // 120%+ utilization
}

/// Budget alert extension for additional functionality
extension BudgetAlertExtension on BudgetAlert {
  /// Get alert color based on type
  Color get alertColor {
    switch (type) {
      case BudgetAlertType.warning:
        return Colors.orange;
      case BudgetAlertType.exceeded:
        return Colors.red;
      case BudgetAlertType.critical:
        return Colors.red.shade800;
    }
  }

  /// Get alert icon based on type
  IconData get alertIcon {
    switch (type) {
      case BudgetAlertType.warning:
        return Icons.warning;
      case BudgetAlertType.exceeded:
        return Icons.error;
      case BudgetAlertType.critical:
        return Icons.dangerous;
    }
  }

  /// Get alert priority (higher number = higher priority)
  int get priority {
    switch (type) {
      case BudgetAlertType.warning:
        return 1;
      case BudgetAlertType.exceeded:
        return 2;
      case BudgetAlertType.critical:
        return 3;
    }
  }
}
