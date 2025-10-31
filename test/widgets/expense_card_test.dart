import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:expense_tracker_app/widgets/expense_card.dart';
import 'package:expense_tracker_app/models/models.dart';

void main() {
  group('ExpenseCard Widget Tests', () {
    late Expense testExpense;
    late Category testCategory;

    setUp(() {
      testExpense = Expense(
        id: '1',
        title: 'Test Expense',
        description: 'Test Description',
        amount: 100.0,
        categoryId: 'food',
        date: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      testCategory = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );
    });

    testWidgets('should display expense information correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExpenseCard(
              expense: testExpense,
              category: testCategory,
            ),
          ),
        ),
      );

      expect(find.text('Test Expense'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('\$100.00'), findsOneWidget);
    });

    testWidgets('should show category icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExpenseCard(
              expense: testExpense,
              category: testCategory,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.restaurant), findsOneWidget);
    });

    testWidgets('should handle tap events', (WidgetTester tester) async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExpenseCard(
              expense: testExpense,
              category: testCategory,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ExpenseCard));
      expect(tapped, true);
    });

    testWidgets('should show swipe actions when showActions is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExpenseCard(
              expense: testExpense,
              category: testCategory,
              showActions: true,
              onEdit: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      // Check if Slidable widget is present
      expect(find.byType(Slidable), findsOneWidget);
    });

    testWidgets('should not show swipe actions when showActions is false', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExpenseCard(
              expense: testExpense,
              category: testCategory,
              showActions: false,
            ),
          ),
        ),
      );

      // Check if Slidable widget is not present
      expect(find.byType(Slidable), findsNothing);
    });

    testWidgets('should handle missing category gracefully', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExpenseCard(
              expense: testExpense,
              category: null,
            ),
          ),
        ),
      );

      expect(find.text('Unknown Category'), findsOneWidget);
      expect(find.byIcon(Icons.help_outline), findsOneWidget);
    });
  });
}
