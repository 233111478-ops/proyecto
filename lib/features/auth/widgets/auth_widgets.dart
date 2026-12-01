import 'package:flutter/material.dart';

import 'package:biophysique/core/theme.dart';

/// Encabezado con el logo y círculos decorativos (mismo estilo del splash).
class AuthHeader extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const AuthHeader({super.key, required this.titulo, required this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: -60,
            right: -70,
            child: _circulo(180, AppColors.acento.withValues(alpha: 0.18)),
          ),
          Positioned(
            top: 40,
            left: -50,
            child: _circulo(110, AppColors.primario.withValues(alpha: 0.08)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.lg),
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.acento.withValues(alpha: 0.35),
                        blurRadius: 28,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: Image.asset('img/logo.png', fit: BoxFit.contain),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitulo,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circulo(double tamano, Color color) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

/// Campo de texto con ícono, usando el InputDecorationTheme de la app.
class AuthCampo extends StatelessWidget {
  final TextEditingController controller;
  final String etiqueta;
  final IconData icono;
  final TextInputType teclado;
  final TextInputAction accion;
  final bool oculto;
  final Widget? sufijo;
  final String? Function(String?)? validator;
  final TextCapitalization capitalizacion;

  const AuthCampo({
    super.key,
    required this.controller,
    required this.etiqueta,
    required this.icono,
    this.teclado = TextInputType.text,
    this.accion = TextInputAction.next,
    this.oculto = false,
    this.sufijo,
    this.validator,
    this.capitalizacion = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: teclado,
      textInputAction: accion,
      obscureText: oculto,
      textCapitalization: capitalizacion,
      validator: validator,
      decoration: InputDecoration(
        labelText: etiqueta,
        prefixIcon: Icon(icono, color: AppColors.primario),
        suffixIcon: sufijo,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.primario.withValues(alpha: 0.15),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primario, width: 1.6),
        ),
      ),
    );
  }
}

/// Validaciones reutilizables para los formularios.
class Validaciones {
  static final RegExp _correo = RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\.\-]+$');

  static String? correo(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Escribe tu correo';
    if (!_correo.hasMatch(texto)) return 'El correo no es válido';
    return null;
  }

  static String? contrasena(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) return 'Escribe tu contraseña';
    if (texto.length < 6) return 'Debe tener al menos 6 caracteres';
    return null;
  }

  static String? nombre(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Escribe tu nombre';
    if (texto.length < 3) return 'El nombre es muy corto';
    return null;
  }
}
