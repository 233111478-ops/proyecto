import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/custom_button.dart';
import 'package:biophysique/data/auth_repository.dart';

import 'registro_screen.dart';
import 'widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthRepository _auth = AuthRepository();
  final _formKey = GlobalKey<FormState>();
  final _correoCtrl = TextEditingController();
  final _contrasenaCtrl = TextEditingController();

  bool _ocultarContrasena = true;
  bool _cargando = false;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _contrasenaCtrl.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);
    try {
      await _auth.iniciarSesion(_correoCtrl.text, _contrasenaCtrl.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (ruta) => false);
    } on FirebaseAuthException catch (e) {
      _mostrarMensaje(AuthRepository.mensajeDeError(e));
    } catch (e) {
      debugPrint('Error al iniciar sesión: $e');
      _mostrarMensaje('Ocurrió un error, intenta de nuevo');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _recuperarContrasena() async {
    final errorCorreo = Validaciones.correo(_correoCtrl.text);
    if (errorCorreo != null) {
      _mostrarMensaje('Escribe tu correo arriba para enviarte el enlace');
      return;
    }

    setState(() => _cargando = true);
    try {
      await _auth.recuperarContrasena(_correoCtrl.text);
      _mostrarMensaje(
        'Si el correo está registrado, recibirás un enlace para restablecer '
        'tu contraseña',
      );
    } on FirebaseAuthException catch (e) {
      _mostrarMensaje(AuthRepository.mensajeDeError(e));
    } catch (e) {
      debugPrint('Error al recuperar contraseña: $e');
      _mostrarMensaje('Ocurrió un error, intenta de nuevo');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarMensaje(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textoPrincipal,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(
                  titulo: 'Bienvenido de nuevo',
                  subtitulo: 'Inicia sesión para continuar con tu pedido',
                ),
                const SizedBox(height: AppSpacing.xl),
                AuthCampo(
                  controller: _correoCtrl,
                  etiqueta: 'Correo electrónico',
                  icono: Icons.email_outlined,
                  teclado: TextInputType.emailAddress,
                  validator: Validaciones.correo,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthCampo(
                  controller: _contrasenaCtrl,
                  etiqueta: 'Contraseña',
                  icono: Icons.lock_outline,
                  accion: TextInputAction.done,
                  oculto: _ocultarContrasena,
                  validator: Validaciones.contrasena,
                  sufijo: IconButton(
                    icon: Icon(
                      _ocultarContrasena
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textoSecundario,
                    ),
                    onPressed: () => setState(
                      () => _ocultarContrasena = !_ocultarContrasena,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _cargando ? null : _recuperarContrasena,
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                      style: TextStyle(color: AppColors.primario),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                CustomButton(
                  texto: _cargando ? 'Ingresando...' : 'Iniciar sesión',
                  icono: _cargando ? Icons.hourglass_top : Icons.login,
                  onPressed: _cargando ? null : _iniciarSesion,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿No tienes cuenta?'),
                    TextButton(
                      onPressed: _cargando
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegistroScreen(),
                              ),
                            ),
                      child: const Text(
                        'Regístrate',
                        style: TextStyle(
                          color: AppColors.primario,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}