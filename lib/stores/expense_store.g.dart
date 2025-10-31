// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ExpenseStore on _ExpenseStore, Store {
  Computed<double>? _$totalExpensesComputed;

  @override
  double get totalExpenses => (_$totalExpensesComputed ??= Computed<double>(
    () => super.totalExpenses,
    name: '_ExpenseStore.totalExpenses',
  )).value;
  Computed<double>? _$monthlyExpensesComputed;

  @override
  double get monthlyExpenses => (_$monthlyExpensesComputed ??= Computed<double>(
    () => super.monthlyExpenses,
    name: '_ExpenseStore.monthlyExpenses',
  )).value;
  Computed<Map<String, double>>? _$categoryWiseExpensesComputed;

  @override
  Map<String, double> get categoryWiseExpenses =>
      (_$categoryWiseExpensesComputed ??= Computed<Map<String, double>>(
        () => super.categoryWiseExpenses,
        name: '_ExpenseStore.categoryWiseExpenses',
      )).value;
  Computed<List<Expense>>? _$recentExpensesComputed;

  @override
  List<Expense> get recentExpenses =>
      (_$recentExpensesComputed ??= Computed<List<Expense>>(
        () => super.recentExpenses,
        name: '_ExpenseStore.recentExpenses',
      )).value;

  late final _$expensesAtom = Atom(
    name: '_ExpenseStore.expenses',
    context: context,
  );

  @override
  ObservableList<Expense> get expenses {
    _$expensesAtom.reportRead();
    return super.expenses;
  }

  @override
  set expenses(ObservableList<Expense> value) {
    _$expensesAtom.reportWrite(value, super.expenses, () {
      super.expenses = value;
    });
  }

  late final _$filteredExpensesAtom = Atom(
    name: '_ExpenseStore.filteredExpenses',
    context: context,
  );

  @override
  ObservableList<Expense> get filteredExpenses {
    _$filteredExpensesAtom.reportRead();
    return super.filteredExpenses;
  }

  @override
  set filteredExpenses(ObservableList<Expense> value) {
    _$filteredExpensesAtom.reportWrite(value, super.filteredExpenses, () {
      super.filteredExpenses = value;
    });
  }

  late final _$selectedCategoryIdAtom = Atom(
    name: '_ExpenseStore.selectedCategoryId',
    context: context,
  );

  @override
  String get selectedCategoryId {
    _$selectedCategoryIdAtom.reportRead();
    return super.selectedCategoryId;
  }

  @override
  set selectedCategoryId(String value) {
    _$selectedCategoryIdAtom.reportWrite(value, super.selectedCategoryId, () {
      super.selectedCategoryId = value;
    });
  }

  late final _$startDateAtom = Atom(
    name: '_ExpenseStore.startDate',
    context: context,
  );

  @override
  DateTime? get startDate {
    _$startDateAtom.reportRead();
    return super.startDate;
  }

  @override
  set startDate(DateTime? value) {
    _$startDateAtom.reportWrite(value, super.startDate, () {
      super.startDate = value;
    });
  }

  late final _$endDateAtom = Atom(
    name: '_ExpenseStore.endDate',
    context: context,
  );

  @override
  DateTime? get endDate {
    _$endDateAtom.reportRead();
    return super.endDate;
  }

  @override
  set endDate(DateTime? value) {
    _$endDateAtom.reportWrite(value, super.endDate, () {
      super.endDate = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_ExpenseStore.isLoading',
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
    name: '_ExpenseStore.errorMessage',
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

  late final _$loadExpensesAsyncAction = AsyncAction(
    '_ExpenseStore.loadExpenses',
    context: context,
  );

  @override
  Future<void> loadExpenses() {
    return _$loadExpensesAsyncAction.run(() => super.loadExpenses());
  }

  late final _$addExpenseAsyncAction = AsyncAction(
    '_ExpenseStore.addExpense',
    context: context,
  );

  @override
  Future<void> addExpense(Expense expense) {
    return _$addExpenseAsyncAction.run(() => super.addExpense(expense));
  }

  late final _$updateExpenseAsyncAction = AsyncAction(
    '_ExpenseStore.updateExpense',
    context: context,
  );

  @override
  Future<void> updateExpense(Expense expense) {
    return _$updateExpenseAsyncAction.run(() => super.updateExpense(expense));
  }

  late final _$deleteExpenseAsyncAction = AsyncAction(
    '_ExpenseStore.deleteExpense',
    context: context,
  );

  @override
  Future<void> deleteExpense(String expenseId) {
    return _$deleteExpenseAsyncAction.run(() => super.deleteExpense(expenseId));
  }

  late final _$_ExpenseStoreActionController = ActionController(
    name: '_ExpenseStore',
    context: context,
  );

  @override
  void setCategoryFilter(String categoryId) {
    final _$actionInfo = _$_ExpenseStoreActionController.startAction(
      name: '_ExpenseStore.setCategoryFilter',
    );
    try {
      return super.setCategoryFilter(categoryId);
    } finally {
      _$_ExpenseStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setDateRangeFilter(DateTime? start, DateTime? end) {
    final _$actionInfo = _$_ExpenseStoreActionController.startAction(
      name: '_ExpenseStore.setDateRangeFilter',
    );
    try {
      return super.setDateRangeFilter(start, end);
    } finally {
      _$_ExpenseStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearFilters() {
    final _$actionInfo = _$_ExpenseStoreActionController.startAction(
      name: '_ExpenseStore.clearFilters',
    );
    try {
      return super.clearFilters();
    } finally {
      _$_ExpenseStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _applyFilters() {
    final _$actionInfo = _$_ExpenseStoreActionController.startAction(
      name: '_ExpenseStore._applyFilters',
    );
    try {
      return super._applyFilters();
    } finally {
      _$_ExpenseStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
expenses: ${expenses},
filteredExpenses: ${filteredExpenses},
selectedCategoryId: ${selectedCategoryId},
startDate: ${startDate},
endDate: ${endDate},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
totalExpenses: ${totalExpenses},
monthlyExpenses: ${monthlyExpenses},
categoryWiseExpenses: ${categoryWiseExpenses},
recentExpenses: ${recentExpenses}
    ''';
  }
}
