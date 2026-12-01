import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/custom_button.dart';

import 'auth_service.dart';
import 'widgets/auth_widgets.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _contrasenaCtrl = TextEditingController();
  final _confirmarCtrl = TextEditingController();

  bool _ocultarContrasena = true;
  bool _aceptaTerminos = false;
  bool _cargando = false;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _correoCtrl.dispose();
    _contrasenaCtrl.dispose();
    _confirmarCtrl.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_aceptaTerminos) {
      _mostrarMensaje('Debes aceptar los términos y condiciones');
      return;
    }

    setState(() => _cargando = true);
    final error = await context.read<AuthService>().registrar(
      nombre: _nombreCtrl.text,
      correo: _correoCtrl.text,
      contrasena: _contrasenaCtrl.text,
    );
    if (!mounted) return;
    setState(() => _cargando = false);

    if (error != null) {
      _mostrarMensaje(error);
      return;
    }
    _mostrarMensaje('¡Cuenta creada! Bienvenido ${_nombreCtrl.text.trim()}');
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

  Widget _botonOjo() {
    return IconButton(
      icon: Icon(
        _ocultarContrasena
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        color: AppColors.textoSecundario,
      ),
      onPressed: () => setState(() => _ocultarContrasena = !_ocultarContrasena),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primario,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(
                  titulo: 'Crea tu cuenta',
                  subtitulo: 'Regístrate para hacer tus pedidos más rápido',
                ),
                const SizedBox(height: AppSpacing.xl),
                AuthCampo(
                  controller: _nombreCtrl,
                  etiqueta: 'Nombre completo',
                  icono: Icons.person_outline,
                  capitalizacion: TextCapitalization.words,
                  validator: Validaciones.nombre,
                ),
                const SizedBox(height: AppSpacing.md),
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
                  oculto: _ocultarContrasena,
                  validator: Validaciones.contrasena,
                  sufijo: _botonOjo(),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthCampo(
                  controller: _confirmarCtrl,
                  etiqueta: 'Confirmar contraseña',
                  icono: Icons.lock_reset_outlined,
                  accion: TextInputAction.done,
                  oculto: _ocultarContrasena,
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) {
                      return 'Confirma tu contraseña';
                    }
                    if (valor != _contrasenaCtrl.text) {
                      return 'Las contraseñas no coinciden';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                CheckboxListTile(
                  value: _aceptaTerminos,
                  onChanged: (valor) =>
                      setState(() => _aceptaTerminos = valor ?? false),
                  activeColor: AppColors.primario,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Acepto los términos y condiciones y el aviso de privacidad',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                CustomButton(
                  texto: _cargando ? 'Creando cuenta...' : 'Registrarme',
                  icono: _cargando ? Icons.hourglass_top : Icons.person_add_alt,
                  onPressed: _cargando ? null : _registrar,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿Ya tienes cuenta?'),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Inicia sesión',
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
