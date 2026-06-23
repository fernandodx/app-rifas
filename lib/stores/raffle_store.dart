import 'package:mobx/mobx.dart';
import '../models/raffle.dart';
import '../services/firebase_service.dart';

part 'raffle_store.g.dart';

// ignore: library_private_types_in_public_api
class RaffleStore = _RaffleStore with _$RaffleStore;

abstract class _RaffleStore with Store {
  final FirebaseService _firebaseService;

  _RaffleStore(this._firebaseService) {
    _firebaseService.getRaffles().listen(
      (List<Raffle> list) {
        runInAction(() {
          raffles.clear();
          raffles.addAll(list);
        });
      },
      onError: (e) {
        runInAction(() {
          errorMessage = 'Erro ao carregar rifas: $e';
        });
      },
    );
  }

  @observable
  ObservableList<Raffle> raffles = ObservableList<Raffle>();

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @computed
  List<Raffle> get openRaffles {
    return raffles.where((r) => r.status.toLowerCase() == 'aberta').toList();
  }

  @computed
  List<Raffle> get closedRaffles {
    return raffles.where((r) => r.status.toLowerCase() == 'fechada').toList();
  }

  @action
  Future<void> addRaffle(Raffle raffle) async {
    isLoading = true;
    errorMessage = null;
    try {
      await _firebaseService.addRaffle(raffle);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
    }
  }
}
