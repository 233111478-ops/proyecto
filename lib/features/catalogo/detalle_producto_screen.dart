import 'package:flutter/material.dart';

import '../../core/widgets/producto_imagen.dart';
import '../auth/auth_service.dart';

import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/carrito_icono.dart';
import 'package:biophysique/features/carrito/carrito.dart';
import 'package:biophysique/models/producto.dart';

class DetalleProductoScreen extends StatefulWidget {
  final Producto producto;
  final Future<Producto?> Function(Producto) onEditar;
  final Future<bool> Function(Producto) onEliminar;

  const DetalleProductoScreen({
    super.key,
    required this.producto,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  late Producto producto = widget.producto;
  bool _procesando = false;

  Future<void> _editar() async {
    setState(() => _procesando = true);
    try {
      final actualizado = await widget.onEditar(producto);
      if (mounted && actualizado != null) {
        setState(() => producto = actualizado);
      }
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  Future<void> _eliminar() async {
    setState(() => _procesando = true);
    try {
      final eliminado = await widget.onEliminar(producto);
      if (mounted && eliminado) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _procesando = false);
    }
  }

  void _agregarAlCarrito(BuildContext context) {
    context.read<Carrito>().agregar(producto);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${producto.nombre} se agregó al carrito'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Widget _seccion(String titulo, String contenido) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.textoPrincipal,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            contenido,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textoPrincipal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(producto.nombre), actions: [CarritoIcono()]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: ElevatedButton.icon(
            onPressed: _procesando ? null : () => _agregarAlCarrito(context),
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text(
              'Agregar al carrito',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (context.watch<AuthService>().usuarioActual?.esAdministrador ==
                true)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    iconSize: 36,
                    padding: const EdgeInsets.all(12),
                    tooltip: 'Editar producto',
                    onPressed: _procesando ? null : _editar,
                    icon: const Icon(Icons.edit_outlined),
                    color: AppColors.primario,
                  ),
                  IconButton(
                    iconSize: 36,
                    padding: const EdgeInsets.all(12),
                    tooltip: 'Eliminar producto',
                    onPressed: _procesando ? null : _eliminar,
                    icon: const Icon(Icons.delete_outline),
                    color: Theme.of(context).colorScheme.error,
                  ),
                ],
              ),
            Container(
              height: 230,
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ProductoImagen(producto.imagen),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              producto.nombre,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.textoPrincipal,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '\$${producto.precio.toStringAsFixed(2)} MXN',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.primario,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _seccion('Descripción del producto', producto.descripcion),
            _seccion('Para qué sirve', producto.funcion),
            _seccion('Propiedades', producto.propiedades),
            const Text(
              'Información orientativa. Consulta las indicaciones del producto y de un profesional de salud.',
              style: TextStyle(color: AppColors.textoSecundario, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
