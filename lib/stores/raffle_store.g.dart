// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'raffle_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$RaffleStore on _RaffleStore, Store {
  Computed<List<Raffle>>? _$openRafflesComputed;

  @override
  List<Raffle> get openRaffles =>
      (_$openRafflesComputed ??= Computed<List<Raffle>>(
        () => super.openRaffles,
        name: '_RaffleStore.openRaffles',
      )).value;

  late final _$rafflesAtom = Atom(
    name: '_RaffleStore.raffles',
    context: context,
  );

  @override
  ObservableList<Raffle> get raffles {
    _$rafflesAtom.reportRead();
    return super.raffles;
  }

  @override
  set raffles(ObservableList<Raffle> value) {
    _$rafflesAtom.reportWrite(value, super.raffles, () {
      super.raffles = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_RaffleStore.isLoading',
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
    name: '_RaffleStore.errorMessage',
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

  late final _$addRaffleAsyncAction = AsyncAction(
    '_RaffleStore.addRaffle',
    context: context,
  );

  @override
  Future<void> addRaffle(Raffle raffle) {
    return _$addRaffleAsyncAction.run(() => super.addRaffle(raffle));
  }

  @override
  String toString() {
    return '''
raffles: ${raffles},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
openRaffles: ${openRaffles}
    ''';
  }
}
