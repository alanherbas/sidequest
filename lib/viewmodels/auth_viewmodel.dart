import 'dart:async';

import '../core/utils/app_error.dart';
import '../models/explorer.dart';
import '../repositories/contracts.dart';
import 'base_viewmodel.dart';

class AuthViewModel extends BaseViewModel {
  AuthViewModel(this.repository) {
    _subscription = repository.changes.listen(
      _changed,
      onError: (Object e) {
        initializing = false;
        error = friendlyError(e);
        notifyListeners();
      },
    );
  }
  final AuthRepository repository;
  StreamSubscription<Explorer?>? _subscription;
  Explorer? user;
  bool initializing = true, busy = false, profileBusy = false;
  String? error, profileError;
  int _generation = 0;
  bool get signedIn => user != null;

  Future<void> _changed(Explorer? account) async {
    final generation = ++_generation;
    user = account;
    initializing = false;
    profileError = null;
    notifyListeners();
    if (account == null) return;
    try {
      final profile = await repository.recoverProfile();
      if (generation == _generation) user = profile;
    } catch (e) {
      if (generation == _generation) profileError = 'Tu cuenta está activa; falta recuperar el perfil. Puedes reintentar desde Perfil.';
    }
    if (generation == _generation) notifyListeners();
  }

  Future<bool> submit({
    required String email,
    required String password,
    String? username,
  }) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      if (username == null) {
        await repository.login(email.trim(), password);
      } else {
        await repository.register(username.trim(), email.trim(), password);
      }
      return true;
    } catch (e) {
      error = friendlyError(e);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> retryProfile() async {
    if (profileBusy || user == null) return;
    profileBusy = true;
    notifyListeners();
    final uid = user!.uid;
    try {
      final recovered = await repository.recoverProfile();
      if (user?.uid == uid) {
        user = recovered;
        profileError = null;
      }
    } catch (e) {
      if (user?.uid == uid) profileError = friendlyError(e);
    } finally {
      profileBusy = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository.logout();
      ++_generation;
      user = null;
      profileError = null;
      return true;
    } catch (e) {
      error = friendlyError(e);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    ++_generation;
    _subscription?.cancel();
    super.dispose();
  }
}
