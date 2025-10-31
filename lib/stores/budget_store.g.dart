// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$BudgetStore on _BudgetStore, Store {
  Computed<Map<String, Budget>>? _$budgetMapComputed;

  @override
  Map<String, Budget> get budgetMap =>
      (_$budgetMapComputed ??= Computed<Map<String, Budget>>(
        () => super.budgetMap,
        name: '_BudgetStore.budgetMap',
      )).value;

  late final _$budgetsAtom = Atom(
    name: '_BudgetStore.budgets',
    context: context,
  );

  @override
  ObservableList<Budget> get budgets {
    _$budgetsAtom.reportRead();
    return super.budgets;
  }

  @override
  set budgets(ObservableList<Budget> value) {
    _$budgetsAtom.reportWrite(value, super.budgets, () {
      super.budgets = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_BudgetStore.isLoading',
    context: context,
  );

  @override
  bool get isLoading {
    _$isLoadingAtom.reportRead();
    return super.isLoading;
  }

  @override
  set isLoading(bool value) {
    _$isLoadingAtom.reportWrite(value, super.isLoading, () {
      super.isLoading = value;
    });
  }

  late final _$errorMessageAtom = Atom(
    name: '_BudgetStore.errorMessage',
    context: context,
  );

  @override
  String? get errorMessage {
    _$errorMessageAtom.reportRead();
    return super.errorMessage;
  }

  @override
  set errorMessage(String? value) {
    _$errorMessageAtom.reportWrite(value, super.errorMessage, () {
      super.errorMessage = value;
    });
  }

  late final _$alertMessageAtom = Atom(
    name: '_BudgetStore.alertMessage',
    context: context,
  );

  @override
  String? get alertMessage {
    _$alertMessageAtom.reportRead();
    return super.alertMessage;
  }

  @override
  set alertMessage(String? value) {
    _$alertMessageAtom.reportWrite(value, super.alertMessage, () {
      super.alertMessage = value;
    });
  }

  late final _$loadBudgetsAsyncAction = AsyncAction(
    '_BudgetStore.loadBudgets',
    context: context,
  );

  @override
  Future<void> loadBudgets() {
    return _$loadBudgetsAsyncAction.run(() => super.loadBudgets());
  }

  late final _$setBudgetAsyncAction = AsyncAction(
    '_BudgetStore.setBudget',
    context: context,
  );

  @override
  Future<void> setBudget(
    String categoryId,
    double amount,
    int month,
    int year,
  ) {
    return _$setBudgetAsyncAction.run(
      () => super.setBudget(categoryId, amount, month, year),
    );
  }

  late final _$deleteBudgetAsyncAction = AsyncAction(
    '_BudgetStore.deleteBudget',
    context: context,
  );

  @override
  Future<void> deleteBudget(String budgetId) {
    return _$deleteBudgetAsyncAction.run(() => super.deleteBudget(budgetId));
  }

  @override
  String toString() {
    return '''
budgets: ${budgets},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
alertMessage: ${alertMessage},
budgetMap: ${budgetMap}
    ''';
  }
}
