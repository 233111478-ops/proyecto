import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:biophysique/models/usuario.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference<Map<String, dynamic>> _usuarios =
      FirebaseFirestore.instance.collection('usuarios');

  User? get usuarioActual => _auth.currentUser;
  Stream<User?> get cambiosDeSesion => _auth.authStateChanges();

  /// Crea la cuenta en Authentication y el perfil en `usuarios/{uid}`.
  Future<void> registrar(
    String nombre,
    String correo,
    String contrasena,
  ) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
    final user = cred.user!;
    await user.updateDisplayName(nombre.trim());

    try {
      await _usuarios
          .doc(user.uid)
          .set(
            Usuario(
              uid: user.uid,
              nombre: nombre.trim(),
              correo: correo.trim().toLowerCase(),
            ).toMap(),
          );
    } on FirebaseException catch (e) {
      // La cuenta ya existe; si el perfil falla, no bloqueamos el registro.
      debugPrint('No se pudo guardar el perfil: ${e.code} ${e.message}');
    }
  }

  Future<void> iniciarSesion(String correo, String contrasena) async {
    await _auth.signInWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  Future<void> recuperarContrasena(String correo) async {
    await _auth.sendPasswordResetEmail(email: correo.trim());
  }

  Future<bool> esAdmin() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    final doc = await FirebaseFirestore.instance
        .collection('admins')
        .doc(uid)
        .get();
    return doc.exists;
  }

  Future<Usuario?> obtenerPerfil() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final doc = await _usuarios.doc(uid).get();
    final datos = doc.data();
    return datos == null ? null : Usuario.fromMap(uid, datos);
  }

  Future<void> actualizarTelefono(String telefono) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _usuarios.doc(uid).update({'telefono': telefono});
  }

  static String mensajeDeError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo';
      case 'invalid-email':
        return 'El correo no es válido';
      case 'weak-password':
        return 'La contraseña es muy débil, mínimo 6 caracteres';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada';
      case 'too-many-requests':
        return 'Demasiados intentos, espera un momento';
      case 'network-request-failed':
        return 'Sin conexión a internet';
      default:
        return 'Ocurrió un error inesperado';
    }
  }
}