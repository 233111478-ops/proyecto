import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import 'auth_repository.dart';

/// Autenticación con Firebase Auth.
class AuthRepositoryFirebase implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final CollectionReference<Map<String, dynamic>> _usuarios = FirebaseFirestore
      .instance
      .collection('usuarios');

  final CollectionReference<Map<String, dynamic>> _admins = FirebaseFirestore
      .instance
      .collection('admins');

  // Verificar si el usuario es administrador.
  Future<bool> esAdministrador(String uid) async {
    try {
      final documento = await _admins.doc(uid).get();

      return documento.exists && documento.data()?['rol'] == 'admin';
    } on FirebaseException catch (e) {
      debugPrint('Error al verificar administrador: ${e.code} ${e.message}');
      return false;
    }
  }

  Future<Usuario> _cargarUsuario(User user) async {
    final administrador = await esAdministrador(user.uid);
    try {
      final doc = await _usuarios.doc(user.uid).get();
      final datos = doc.data();

      if (doc.exists && datos != null) {
        return Usuario.fromMap(user.uid, datos, esAdministrador: administrador);
      }
    } on FirebaseException catch (e) {
      debugPrint('Firestore al leer usuario: ${e.code} ${e.message}');
    }

    return Usuario(
      uid: user.uid,
      esAdministrador: administrador,
      nombre: user.displayName ?? user.email?.split('@').first ?? 'Usuario',
      correo: user.email ?? '',
    );
  }

  @override
  Future<Usuario?> obtenerSesionActual() async {
    final user = await _auth.authStateChanges().first;

    return user == null ? null : _cargarUsuario(user);
  }

  @override
  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: correo.trim(),
        password: contrasena,
      );

      return await _cargarUsuario(cred.user!);
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth al iniciar sesión: ${e.code} ${e.message}');

      throw AuthException(_traducir(e.code));
    }
  }

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    final UserCredential cred;

    try {
      cred = await _auth.createUserWithEmailAndPassword(
        email: correo.trim(),
        password: contrasena,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth al registrar: ${e.code} ${e.message}');

      throw AuthException(_traducir(e.code));
    }

    final user = cred.user!;

    final usuario = Usuario(
      uid: user.uid,
      nombre: nombre.trim(),
      correo: correo.trim().toLowerCase(),
    );

    await user.updateDisplayName(usuario.nombre);

    try {
      await _usuarios.doc(user.uid).set({
        ...usuario.toMap(),
        'creadoEn': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      debugPrint('Firestore al guardar usuario: ${e.code} ${e.message}');
    }

    return usuario;
  }

  @override
  Future<void> cerrarSesion() => _auth.signOut();

  String _traducir(String codigo) {
    switch (codigo) {
      case 'invalid-email':
        return 'El correo no es válido';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Correo o contraseña incorrectos';

      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo';

      case 'weak-password':
        return 'La contraseña es muy débil';

      case 'user-disabled':
        return 'Esta cuenta está deshabilitada';

      case 'operation-not-allowed':
        return 'El inicio con correo no está habilitado en Firebase';

      case 'too-many-requests':
        return 'Demasiados intentos, espera un momento';

      case 'network-request-failed':
        return 'Sin conexión a internet';

      default:
        return 'Ocurrió un error ($codigo)';
    }
  }
}
