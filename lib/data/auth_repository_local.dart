import '../models/usuario.dart';
import 'auth_repository.dart';

/// Implementación en memoria (MVP). Los datos se pierden al cerrar la app.
class AuthRepositoryLocal implements AuthRepository {
  // correo -> (usuario, contraseña)
  final Map<String, ({Usuario usuario, String contrasena})> _cuentas = {
    'demo@biophysique.com': (
      usuario: const Usuario(
        uid: 'demo',
        nombre: 'Usuario Demo',
        correo: 'demo@biophysique.com',
      ),
      contrasena: '123456',
    ),
  };

  Usuario? _sesion;

  @override
  Future<Usuario?> obtenerSesionActual() async => _sesion;

  @override
  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final cuenta = _cuentas[correo.trim().toLowerCase()];
    if (cuenta == null) {
      throw const AuthException('No existe una cuenta con ese correo');
    }
    if (cuenta.contrasena != contrasena) {
      throw const AuthException('La contraseña es incorrecta');
    }
    return _sesion = cuenta.usuario;
  }

  @override
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final clave = correo.trim().toLowerCase();
    if (_cuentas.containsKey(clave)) {
      throw const AuthException('Ya existe una cuenta con ese correo');
    }
    final usuario = Usuario(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: nombre.trim(),
      correo: clave,
    );
    _cuentas[clave] = (usuario: usuario, contrasena: contrasena);
    return _sesion = usuario;
  }

  @override
  Future<void> cerrarSesion() async {
    _sesion = null;
  }
}
