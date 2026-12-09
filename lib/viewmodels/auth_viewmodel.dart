import 'dart:async';

import '../core/utils/app_error.dart';
import '../core/utils/validators.dart';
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
  bool savingProfile = false;
  String? profileSaveError;
  String? pendingEmail;
  int _generation = 0;
  bool get signedIn => user != null;

  Future<void> _changed(Explorer? account) async {
    if (account?.uid != user?.uid) pendingEmail = null;
    final generation = ++_generation;
    user = account;
    initializing = false;
    profileError = null;
    profileSaveError = null;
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
    if (busy || savingProfile) return false;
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

  void clearProfileSaveError() {
    profileSaveError = null;
    notifyListeners();
  }

  Future<bool> updateProfile(
    String username, {
    String? email,
    String? password,
  }) async {
    if (savingProfile || busy || user == null) return false;
    profileSaveError = Validators.name(username);
    if (email != null) profileSaveError ??= Validators.email(email);
    final emailChanged =
        email != null &&
        email.trim().toLowerCase() != user!.email.toLowerCase();
    if (emailChanged && (password == null || password.isEmpty)) {
      profileSaveError ??=
          'Escribe tu contraseña actual para cambiar el correo.';
    }
    if (profileSaveError != null) {
      notifyListeners();
      return false;
    }
    final generation = ++_generation;
    final uid = user!.uid;
    final nameChanged = username.trim() != user!.username;
    savingProfile = true;
    notifyListeners();
    var nameSaved = false;
    try {
      final saved = nameChanged
          ? await repository.updateProfile(username.trim())
          : user!;
      if (generation != _generation || user?.uid != uid) return false;
      nameSaved = nameChanged;
      user = saved;
      profileError = null;
      if (emailChanged) {
        // Reautenticar emite userChanges; el uid mantiene el aislamiento.
        await repository.requestEmailChange(email.trim(), password!);
        if (user?.uid != uid) return false;
        pendingEmail = email.trim();
      }
      return true;
    } catch (e) {
      if (user?.uid == uid) {
        profileSaveError =
            '${nameSaved ? 'El nombre se guardó. ' : ''}${friendlyError(e)}';
      }
      return false;
    } finally {
      savingProfile = false;
      notifyListeners();
    }
  }

  Future<void> refreshAccount() async {
    if (profileBusy || savingProfile || user == null) return;
    final uid = user!.uid;
    profileBusy = true;
    profileError = null;
    notifyListeners();
    try {
      final saved = await repository.refreshAccount();
      if (user?.uid == uid) {
        ++_generation;
        user = saved;
        profileError = null;
        if (saved.email.toLowerCase() == pendingEmail?.toLowerCase()) {
          pendingEmail = null;
        }
      }
    } catch (e) {
      if (user?.uid == uid) profileError = friendlyError(e);
    } finally {
      profileBusy = false;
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
