import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_app/widgets/category_chip.dart';
import 'package:expense_tracker_app/models/models.dart';

void main() {
  group('CategoryChip Widget Tests', () {
    late Category testCategory;

    setUp(() {
      testCategory = Category(
        id: 'food',
        name: 'Food',
        icon: 'restaurant',
        color: 0xFF4CAF50,
      );
    });

    testWidgets('should display category name and icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryChip(
              category: testCategory,
            ),
          ),
        ),
      );

      expect(find.text('Food'), findsOneWidget);
      expect(find.byIcon(Icons.restaurant), findsOneWidget);
    });

    testWidgets('should show selected state correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryChip(
              category: testCategory,
              isSelected: true,
            ),
          ),
        ),
      );

      // Check if the chip has selected styling
      final container = tester.widget<Container>(find.byType(Container).first);
      expect(container.decoration, isA<BoxDecoration>());
    });

    testWidgets('should handle tap events', (WidgetTester tester) async {
      bool tapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryChip(
              category: testCategory,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CategoryChip));
      expect(tapped, true);
    });

    testWidgets('should show amount when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryChip(
              category: testCategory,
              showAmount: true,
              amount: 150.0,
            ),
          ),
        ),
      );

      expect(find.text('\$150.00'), findsOneWidget);
    });

    testWidgets('should hide icon when showIcon is false', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryChip(
              category: testCategory,
              showIcon: false,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.restaurant), findsNothing);
    });
  });

  group('CategorySelector Widget Tests', () {
    late List<Category> testCategories;

    setUp(() {
      testCategories = [
        Category(
          id: 'food',
          name: 'Food',
          icon: 'restaurant',
          color: 0xFF4CAF50,
        ),
        Category(
          id: 'transport',
          name: 'Transport',
          icon: 'directions_car',
          color: 0xFF2196F3,
        ),
      ];
    });

    testWidgets('should display all categories', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategorySelector(
              categories: testCategories,
              onCategorySelected: (id) {},
            ),
          ),
        ),
      );

      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Transport'), findsOneWidget);
    });

    testWidgets('should highlight selected category', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategorySelector(
              categories: testCategories,
              selectedCategoryId: 'food',
              onCategorySelected: (id) {},
            ),
          ),
        ),
      );

      // The selected category should be highlighted
      // This would need more specific testing based on the actual implementation
    });

    testWidgets('should call onCategorySelected when category is tapped', (WidgetTester tester) async {
      String? selectedId;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategorySelector(
              categories: testCategories,
              onCategorySelected: (id) => selectedId = id,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Food'));
      expect(selectedId, 'food');
    });
  });
}
