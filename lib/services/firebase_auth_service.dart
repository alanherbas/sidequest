import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/explorer.dart';

class FirebaseAuthService {
  FirebaseAuthService(this.auth);
  final FirebaseAuth auth;
  Completer<void>? _registration;
  Explorer? get current => map(auth.currentUser);
  Stream<Explorer?> get changes => auth.userChanges().asyncMap((_) async {
    await _registration?.future;
    return map(auth.currentUser);
  });
  static Explorer? map(User? user) => user == null
      ? null
      : Explorer(
          uid: user.uid,
          username: user.displayName?.trim().isNotEmpty == true
              ? user.displayName!
              : 'Explorador',
          email: user.email ?? '',
        );
  Future<void> login(String email, String password) async {
    await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String name, String email, String password) async {
    final registration = Completer<void>();
    _registration = registration;
    try {
      final result = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await result.user!.updateDisplayName(name);
    } finally {
      _registration = null;
      registration.complete();
    }
  }

  Future<void> logout() => auth.signOut();

  Future<void> requestEmailChange(String email, String password) async {
    final user = auth.currentUser;
    if (user?.email == null) {
      throw FirebaseAuthException(code: 'unauthenticated');
    }
    await user!.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
    await user.verifyBeforeUpdateEmail(email);
  }

  Future<void> reload() async {
    await auth.currentUser?.reload();
    await auth.currentUser?.getIdToken(true);
  }
}
