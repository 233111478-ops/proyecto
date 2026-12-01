import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/custom_button.dart';

import 'auth_service.dart';
import 'registro_screen.dart';
import 'widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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
    final error = await context.read<AuthService>().iniciarSesion(
      correo: _correoCtrl.text,
      contrasena: _contrasenaCtrl.text,
    );
    if (!mounted) return;
    setState(() => _cargando = false);

    if (error != null) {
      _mostrarMensaje(error);
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, '/home', (ruta) => false);
  }

  void _mostrarMensaje(String texto) {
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
                    onPressed: () => _mostrarMensaje(
                      'La recuperación de contraseña estará disponible pronto',
                    ),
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
                      onPressed: () => Navigator.push(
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
