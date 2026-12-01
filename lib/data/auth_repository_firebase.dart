import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import 'auth_repository.dart';

/// Autenticación con Firebase Auth (correo y contraseña).
/// Los datos extra del usuario (nombre) se guardan en Firestore,
/// en la colección "usuarios", con el uid como id del documento.
class AuthRepositoryFirebase implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference<Map<String, dynamic>> _usuarios =
      FirebaseFirestore.instance.collection('usuarios');

  Future<Usuario> _cargarUsuario(User user) async {
    try {
      final doc = await _usuarios.doc(user.uid).get();
      final datos = doc.data();
      if (doc.exists && datos != null) {
        return Usuario.fromMap(user.uid, datos);
      }
    } on FirebaseException catch (e) {
      // Si Firestore falla (reglas, red), usamos lo que tiene Auth.
      debugPrint('Firestore al leer usuario: ${e.code} ${e.message}');
    }
    return Usuario(
      uid: user.uid,
      nombre: user.displayName ?? user.email?.split('@').first ?? 'Usuario',
      correo: user.email ?? '',
    );
  }

  @override
  Future<Usuario?> obtenerSesionActual() async {
    // En web la sesión guardada tarda un momento en cargarse,
    // por eso se espera el primer evento en lugar de usar currentUser.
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
      return _cargarUsuario(cred.user!);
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
      // La cuenta ya quedó creada en Auth; solo avisamos en consola.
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
