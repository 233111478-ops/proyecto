import 'package:flutter/foundation.dart';

import 'package:biophysique/data/auth_repository.dart';
import 'package:biophysique/models/usuario.dart';

/// Estado de la sesión para toda la app (Provider).
/// No sabe si los datos vienen de memoria o de Firebase:
/// eso lo decide el [AuthRepository] que se le pase en main.dart.
class AuthService extends ChangeNotifier {
  AuthService(this._repositorio) {
    _restaurarSesion();
  }

  final AuthRepository _repositorio;
  Usuario? _usuarioActual;

  Usuario? get usuarioActual => _usuarioActual;
  bool get haySesion => _usuarioActual != null;

  Future<void> _restaurarSesion() async {
    _usuarioActual = await _repositorio.obtenerSesionActual();
    notifyListeners();
  }

  /// Regresa null si todo salió bien, o un mensaje de error.
  Future<String?> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    try {
      _usuarioActual = await _repositorio.iniciarSesion(
        correo: correo,
        contrasena: contrasena,
      );
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error, intenta de nuevo';
    }
  }

  /// Regresa null si todo salió bien, o un mensaje de error.
  Future<String?> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    try {
      _usuarioActual = await _repositorio.registrar(
        nombre: nombre,
        correo: correo,
        contrasena: contrasena,
      );
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error, intenta de nuevo';
    }
  }

  Future<void> cerrarSesion() async {
    await _repositorio.cerrarSesion();
    _usuarioActual = null;
    notifyListeners();
  }
}
