// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AuthStore on _AuthStore, Store {
  Computed<bool>? _$isAuthenticatedComputed;

  @override
  bool get isAuthenticated => (_$isAuthenticatedComputed ??= Computed<bool>(
    () => super.isAuthenticated,
    name: '_AuthStore.isAuthenticated',
  )).value;
  Computed<bool>? _$isAdminComputed;

  @override
  bool get isAdmin => (_$isAdminComputed ??= Computed<bool>(
    () => super.isAdmin,
    name: '_AuthStore.isAdmin',
  )).value;

  late final _$userAtom = Atom(name: '_AuthStore.user', context: context);

  @override
  User? get user {
    _$userAtom.reportRead();
    return super.user;
  }

  @override
  set user(User? value) {
    _$userAtom.reportWrite(value, super.user, () {
      super.user = value;
    });
  }

  late final _$appUserAtom = Atom(name: '_AuthStore.appUser', context: context);

  @override
  AppUser? get appUser {
    _$appUserAtom.reportRead();
    return super.appUser;
  }

  @override
  set appUser(AppUser? value) {
    _$appUserAtom.reportWrite(value, super.appUser, () {
      super.appUser = value;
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

  late final _$signInWithEmailAsyncAction = AsyncAction(
    '_AuthStore.signInWithEmail',
    context: context,
  );

  @override
  Future<void> signInWithEmail(String email, String password) {
    return _$signInWithEmailAsyncAction.run(
      () => super.signInWithEmail(email, password),
    );
  }

  late final _$registerWithEmailAsyncAction = AsyncAction(
    '_AuthStore.registerWithEmail',
    context: context,
  );

  @override
  Future<void> registerWithEmail(String email, String password) {
    return _$registerWithEmailAsyncAction.run(
      () => super.registerWithEmail(email, password),
    );
  }

  late final _$signInWithGoogleAsyncAction = AsyncAction(
    '_AuthStore.signInWithGoogle',
    context: context,
  );

  @override
  Future<void> signInWithGoogle() {
    return _$signInWithGoogleAsyncAction.run(() => super.signInWithGoogle());
  }

  late final _$signOutAsyncAction = AsyncAction(
    '_AuthStore.signOut',
    context: context,
  );

  @override
  Future<void> signOut() {
    return _$signOutAsyncAction.run(() => super.signOut());
  }

  late final _$updateProfileAsyncAction = AsyncAction(
    '_AuthStore.updateProfile',
    context: context,
  );

  @override
  Future<void> updateProfile(String nome, String telefone) {
    return _$updateProfileAsyncAction.run(
      () => super.updateProfile(nome, telefone),
    );
  }

  @override
  String toString() {
    return '''
user: ${user},
appUser: ${appUser},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
isAuthenticated: ${isAuthenticated},
isAdmin: ${isAdmin}
    ''';
  }
}
