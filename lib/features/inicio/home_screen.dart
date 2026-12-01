import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/carrito_icono.dart';
import 'package:biophysique/core/widgets/custom_button.dart';
import 'package:biophysique/features/auth/auth_service.dart';
import 'package:biophysique/features/carrito/carrito.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String _nombreDoctor = 'Dr. Martín Luna Guitron';

  /// Tarjeta de categoría; ocupa una cuarta parte del ancho.
  /// Al tocarla abre el catálogo filtrado por esa categoría.
  Widget _categoria(BuildContext context, IconData icono, String texto) {
    return Expanded(
      child: GestureDetector(
        onTap: () =>
            Navigator.pushNamed(context, '/catalogo', arguments: texto),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm + 4,
            horizontal: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, color: AppColors.primario, size: 26),
              const SizedBox(height: AppSpacing.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  texto,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textoPrincipal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Fondo blanco circular con sombra para los íconos del encabezado.
  Widget _botonCircular({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Future<void> _confirmarCerrarSesion(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que quieres salir de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;

    context.read<Carrito>().vaciar();
    await context.read<AuthService>().cerrarSesion();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (ruta) => false);
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthService>().usuarioActual;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.fondo, AppColors.primarioClaro],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado: logo, saludo, carrito y cerrar sesión
                Row(
                  children: [
                    Image.asset('img/logo.png', height: 40),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bienvenido,',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textoSecundario,
                            ),
                          ),
                          Text(
                            usuario?.nombre ?? 'Invitado',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textoPrincipal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _botonCircular(
                      child: CarritoIcono(color: AppColors.primario),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _botonCircular(
                      child: IconButton(
                        tooltip: 'Cerrar sesión',
                        icon: const Icon(
                          Icons.logout,
                          color: AppColors.primario,
                        ),
                        onPressed: () => _confirmarCerrarSesion(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Bienestar natural',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontSize: 26, color: AppColors.primario),
                ),
                const SizedBox(height: AppSpacing.sm),

                // Tarjeta del médico
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm + 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primarioClaro,
                        child: Icon(
                          Icons.medical_services_outlined,
                          color: AppColors.primario,
                        ),
                      ),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Médico homeópata',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textoSecundario,
                              ),
                            ),
                            Text(
                              _nombreDoctor,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textoPrincipal,
                              ),
                            ),
                            SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: AppColors.primario,
                                ),
                                SizedBox(width: 2),
                                Text(
                                  'Ixmiquilpan, Hidalgo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textoSecundario,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Tarjeta principal: usa el espacio que sobra
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 150),
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.acento.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 26,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'img/home.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Text(
                          'Tu camino hacia el bienestar',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textoPrincipal,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Consulta para qué sirve cada producto y arma tu pedido.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        CustomButton(
                          texto: 'Explorar productos',
                          icono: Icons.storefront,
                          onPressed: () =>
                              Navigator.pushNamed(context, '/catalogo'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Categorías
                const Text(
                  'Categorías',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textoPrincipal,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    _categoria(context, Icons.eco_outlined, 'Digestión'),
                    const SizedBox(width: AppSpacing.sm),
                    _categoria(context, Icons.spa_outlined, 'Relajación'),
                    const SizedBox(width: AppSpacing.sm),
                    _categoria(context, Icons.shield_outlined, 'Defensas'),
                    const SizedBox(width: AppSpacing.sm),
                    _categoria(
                      context,
                      Icons.accessibility_new,
                      'Articulaciones',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
