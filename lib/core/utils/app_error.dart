import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';

class AppException implements Exception {
  const AppException(this.message);
  final String message;
  @override
  String toString() => message;
}

String friendlyError(Object error) {
  if (error is AppException) return error.message;
  if (error is SocketException || error is TimeoutException) {
    return 'No pudimos conectar. Revisa Internet y vuelve a intentar.';
  }
  if (error is FirebaseException) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'El correo o la contraseña no son correctos.',
      'email-already-in-use' =>
        'Este correo ya tiene una cuenta. Inicia sesión.',
      'invalid-email' => 'El correo no es válido.',
      'weak-password' => 'Elige una contraseña más segura.',
      'requires-recent-login' =>
        'Confirma tu contraseña actual o vuelve a iniciar sesión.',
      'user-token-expired' || 'invalid-user-token' =>
        'Vuelve a iniciar sesión con tu correo actualizado.',
      'operation-not-allowed' =>
        'No se pudo realizar el cambio. Revisa la configuración de tu cuenta.',
      'too-many-requests' => 'Demasiados intentos. Espera un momento.',
      'user-disabled' => 'Esta cuenta está deshabilitada.',
      'network-request-failed' ||
      'unavailable' => 'Sin conexión. Revisa Internet y reintenta.',
      'permission-denied' =>
        'No tienes permiso para esta operación. Revisa tu sesión.',
      'unauthenticated' => 'Tu sesión terminó. Vuelve a iniciar sesión.',
      _ => 'No se pudo completar la operación. Vuelve a intentar.',
    };
  }
  return 'Ocurrió un problema. Vuelve a intentar.';
}
