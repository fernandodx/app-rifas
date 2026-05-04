import 'package:mobx/mobx.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import '../models/app_user.dart';

part 'auth_store.g.dart';

// ignore: library_private_types_in_public_api
class AuthStore = _AuthStore with _$AuthStore;

abstract class _AuthStore with Store {
  final AuthService _authService;
  final FirebaseService _firebaseService;

  _AuthStore(this._authService, this._firebaseService) {
    _authService.user.listen((User? firebaseUser) async {
      user = firebaseUser;
      if (firebaseUser != null) {
        isLoading = true;
        try {
          var profile = await _firebaseService.getUserProfile(firebaseUser.uid);
          if (profile == null) {
            profile = AppUser(
              id: firebaseUser.uid,
              email: firebaseUser.email ?? '',
              role: 'user',
            );
            await _firebaseService.createUserProfile(profile);
          }
          appUser = profile;
        } catch (e) {
          errorMessage = 'Erro ao carregar perfil: $e';
        } finally {
          isLoading = false;
        }
      } else {
        appUser = null;
      }
    });
  }

  @observable
  User? user;

  @observable
  AppUser? appUser;

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @computed
  bool get isAuthenticated => user != null;

  @computed
  bool get isAdmin => appUser?.role == 'admin';

  @action
  Future<void> signInWithEmail(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    try {
      final result = await _authService.signInWithEmail(email, password);
      if (result == null) {
        errorMessage = 'Falha no login. Verifique suas credenciais.';
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> registerWithEmail(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    try {
      final result = await _authService.createUserWithEmail(email, password);
      if (result == null) {
        errorMessage = 'Falha ao criar conta.';
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> signInWithGoogle() async {
    isLoading = true;
    errorMessage = null;
    try {
      final result = await _authService.signInWithGoogle();
      if (result == null) {
        errorMessage = 'Falha no login com Google.';
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> signOut() async {
    isLoading = true;
    try {
      await _authService.signOut();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> updateProfile(String nome, String telefone) async {
    if (appUser == null) return;
    
    isLoading = true;
    errorMessage = null;
    try {
      final updatedUser = appUser!.copyWith(nome: nome, telefone: telefone);
      await _firebaseService.updateUserProfile(updatedUser);
      appUser = updatedUser;
    } catch (e) {
      errorMessage = 'Erro ao atualizar perfil: $e';
    } finally {
      isLoading = false;
    }
  }
}
