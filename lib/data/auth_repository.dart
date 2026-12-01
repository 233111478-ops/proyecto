import '../models/usuario.dart';

/// Error de autenticación con un mensaje listo para mostrar al usuario.
class AuthException implements Exception {
  final String mensaje;
  const AuthException(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Contrato para autenticar usuarios.
/// Etapa 1: implementación local. Etapa 2: implementación con Firebase.
abstract class AuthRepository {
  /// Usuario con sesión abierta al iniciar la app (o null).
  Future<Usuario?> obtenerSesionActual();

  /// Lanza [AuthException] si falla.
  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  });

  /// Lanza [AuthException] si falla.
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  });

  Future<void> cerrarSesion();
}
