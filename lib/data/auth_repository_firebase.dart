// ============================================================
// PLANTILLA para la Etapa 2 (Firebase). Está comentada para que
// el proyecto compile sin las dependencias de Firebase.
//
// Pasos para activarla:
//   1. flutterfire configure            (genera firebase_options.dart)
//   2. flutter pub add firebase_core firebase_auth cloud_firestore
//   3. En Firebase Console habilita Authentication > Correo/contraseña
//      y crea la base de datos de Firestore.
//   4. Descomenta este archivo.
//   5. En main.dart:
//        WidgetsFlutterBinding.ensureInitialized();
//        await Firebase.initializeApp(
//          options: DefaultFirebaseOptions.currentPlatform);
//      y cambia AuthRepositoryLocal() por AuthRepositoryFirebase().
//
// Las pantallas y AuthService NO cambian.
// ============================================================

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// import '../models/usuario.dart';
// import 'auth_repository.dart';
//
// class AuthRepositoryFirebase implements AuthRepository {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final CollectionReference<Map<String, dynamic>> _usuarios =
//       FirebaseFirestore.instance.collection('usuarios');
//
//   Future<Usuario> _cargarUsuario(User user) async {
//     final doc = await _usuarios.doc(user.uid).get();
//     if (doc.exists && doc.data() != null) {
//       return Usuario.fromMap(user.uid, doc.data()!);
//     }
//     return Usuario(
//       uid: user.uid,
//       nombre: user.displayName ?? 'Usuario',
//       correo: user.email ?? '',
//     );
//   }
//
//   @override
//   Future<Usuario?> obtenerSesionActual() async {
//     final user = _auth.currentUser;
//     return user == null ? null : _cargarUsuario(user);
//   }
//
//   @override
//   Future<Usuario> iniciarSesion({
//     required String correo,
//     required String contrasena,
//   }) async {
//     try {
//       final cred = await _auth.signInWithEmailAndPassword(
//         email: correo.trim(),
//         password: contrasena,
//       );
//       return _cargarUsuario(cred.user!);
//     } on FirebaseAuthException catch (e) {
//       throw AuthException(_traducir(e.code));
//     }
//   }
//
//   @override
//   Future<Usuario> registrar({
//     required String nombre,
//     required String correo,
//     required String contrasena,
//   }) async {
//     try {
//       final cred = await _auth.createUserWithEmailAndPassword(
//         email: correo.trim(),
//         password: contrasena,
//       );
//       final user = cred.user!;
//       await user.updateDisplayName(nombre.trim());
//       final usuario = Usuario(
//         uid: user.uid,
//         nombre: nombre.trim(),
//         correo: correo.trim().toLowerCase(),
//       );
//       await _usuarios.doc(user.uid).set({
//         ...usuario.toMap(),
//         'creadoEn': FieldValue.serverTimestamp(),
//       });
//       return usuario;
//     } on FirebaseAuthException catch (e) {
//       throw AuthException(_traducir(e.code));
//     }
//   }
//
//   @override
//   Future<void> cerrarSesion() => _auth.signOut();
//
//   String _traducir(String codigo) {
//     switch (codigo) {
//       case 'invalid-email':
//         return 'El correo no es válido';
//       case 'user-not-found':
//       case 'wrong-password':
//       case 'invalid-credential':
//         return 'Correo o contraseña incorrectos';
//       case 'email-already-in-use':
//         return 'Ya existe una cuenta con ese correo';
//       case 'weak-password':
//         return 'La contraseña es muy débil';
//       case 'too-many-requests':
//         return 'Demasiados intentos, espera un momento';
//       case 'network-request-failed':
//         return 'Sin conexión a internet';
//       default:
//         return 'Ocurrió un error, intenta de nuevo';
//     }
//   }
// }
