// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AuthStore on _AuthStore, Store {
  Computed<String>? _$userDisplayNameComputed;

  @override
  String get userDisplayName => (_$userDisplayNameComputed ??= Computed<String>(
    () => super.userDisplayName,
    name: '_AuthStore.userDisplayName',
  )).value;
  Computed<String>? _$userEmailComputed;

  @override
  String get userEmail => (_$userEmailComputed ??= Computed<String>(
    () => super.userEmail,
    name: '_AuthStore.userEmail',
  )).value;

  late final _$currentUserAtom = Atom(
    name: '_AuthStore.currentUser',
    context: context,
  );

  @override
  User? get currentUser {
    _$currentUserAtom.reportRead();
    return super.currentUser;
  }

  @override
  set currentUser(User? value) {
    _$currentUserAtom.reportWrite(value, super.currentUser, () {
      super.currentUser = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_AuthStore.isLoading',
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

  late final _$isLoggedInAtom = Atom(
    name: '_AuthStore.isLoggedIn',
    context: context,
  );

  @override
  bool get isLoggedIn {
    _$isLoggedInAtom.reportRead();
    return super.isLoggedIn;
  }

  @override
  set isLoggedIn(bool value) {
    _$isLoggedInAtom.reportWrite(value, super.isLoggedIn, () {
      super.isLoggedIn = value;
    });
  }

  late final _$errorMessageAtom = Atom(
    name: '_AuthStore.errorMessage',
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

  late final _$successMessageAtom = Atom(
    name: '_AuthStore.successMessage',
    context: context,
  );

  @override
  String? get successMessage {
    _$successMessageAtom.reportRead();
    return super.successMessage;
  }

  @override
  set successMessage(String? value) {
    _$successMessageAtom.reportWrite(value, super.successMessage, () {
      super.successMessage = value;
    });
  }

  late final _$loginAsyncAction = AsyncAction(
    '_AuthStore.login',
    context: context,
  );

  @override
  Future<bool> login(String email, String password, {bool rememberMe = false}) {
    return _$loginAsyncAction.run(
      () => super.login(email, password, rememberMe: rememberMe),
    );
  }

  late final _$signUpAsyncAction = AsyncAction(
    '_AuthStore.signUp',
    context: context,
  );

  @override
  Future<bool> signUp(
    String email,
    String password,
    String name, {
    bool rememberMe = false,
  }) {
    return _$signUpAsyncAction.run(
      () => super.signUp(email, password, name, rememberMe: rememberMe),
    );
  }

  late final _$logoutAsyncAction = AsyncAction(
    '_AuthStore.logout',
    context: context,
  );

  @override
  Future<void> logout() {
    return _$logoutAsyncAction.run(() => super.logout());
  }

  late final _$loadUserSessionAsyncAction = AsyncAction(
    '_AuthStore.loadUserSession',
    context: context,
  );

  @override
  Future<void> loadUserSession() {
    return _$loadUserSessionAsyncAction.run(() => super.loadUserSession());
  }

  late final _$updateProfileAsyncAction = AsyncAction(
    '_AuthStore.updateProfile',
    context: context,
  );

  @override
  Future<void> updateProfile(String name) {
    return _$updateProfileAsyncAction.run(() => super.updateProfile(name));
  }

  late final _$autoLoginAsyncAction = AsyncAction(
    '_AuthStore.autoLogin',
    context: context,
  );

  @override
  Future<bool> autoLogin() {
    return _$autoLoginAsyncAction.run(() => super.autoLogin());
  }

  late final _$_AuthStoreActionController = ActionController(
    name: '_AuthStore',
    context: context,
  );

  @override
  void clearMessages() {
    final _$actionInfo = _$_AuthStoreActionController.startAction(
      name: '_AuthStore.clearMessages',
    );
    try {
      return super.clearMessages();
    } finally {
      _$_AuthStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
currentUser: ${currentUser},
isLoading: ${isLoading},
isLoggedIn: ${isLoggedIn},
errorMessage: ${errorMessage},
successMessage: ${successMessage},
userDisplayName: ${userDisplayName},
userEmail: ${userEmail}
    ''';
  }
}
