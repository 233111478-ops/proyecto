import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/carrito_icono.dart';
import 'package:biophysique/core/widgets/producto_imagen.dart';
import 'package:biophysique/data/producto_repository.dart';
import 'package:biophysique/features/carrito/carrito.dart';
import 'package:biophysique/models/producto.dart';

import 'producto_form_screen.dart';

class DetalleProductoScreen extends StatefulWidget {
  final Producto producto;
  final bool esAdmin;

  /// true cuando se muestra el catálogo local (sin conexión): no se puede
  /// comprar ni administrar.
  final bool soloLectura;

  const DetalleProductoScreen({
    super.key,
    required this.producto,
    this.esAdmin = false,
    this.soloLectura = false,
  });

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  int cantidad = 1;

  Producto get producto => widget.producto;

  bool get _puedeComprar => !widget.soloLectura && producto.disponible;

  Future<void> _editar() async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductoFormScreen(producto: producto),
      ),
    );
    if (cambio == true && mounted) {
      // Evita conservar el precio anterior en el carrito de esta sesión.
      context.read<Carrito>().eliminar(producto);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Producto actualizado')));
      Navigator.pop(context, true);
    }
  }

  Future<void> _eliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.delete_forever_outlined,
          color: Theme.of(dialogContext).colorScheme.error,
        ),
        title: const Text('¿Quitar del catálogo?'),
        content: Text(
          '"${producto.nombre}" se eliminará de forma permanente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Sí, eliminar',
              style: TextStyle(color: Theme.of(dialogContext).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    try {
      await ProductoRepository().eliminarProducto(producto.id);
      if (!mounted) return;
      context.read<Carrito>().eliminar(producto);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Producto eliminado')));
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Error al eliminar el producto: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo eliminar. Revisa tu conexión y permisos.'),
        ),
      );
    }
  }

  void _agregarAlCarrito() {
    final agregado = context.read<Carrito>().agregar(
      producto,
      cantidad: cantidad,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            agregado
                ? '$cantidad × ${producto.nombre} en tu carrito'
                : 'No hay suficientes piezas disponibles',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  // ---- Encabezado con la imagen en círculo ----

  Color _colorEstado() {
    if (widget.soloLectura) return AppColors.textoSecundario;
    return producto.disponible
        ? Colors.green.shade700
        : Theme.of(context).colorScheme.error;
  }

  String _textoEstado() {
    if (widget.soloLectura) return 'Sin conexión';
    return producto.disponible ? 'Disponible' : 'Agotado';
  }

  IconData _iconoEstado() {
    if (widget.soloLectura) return Icons.cloud_off_outlined;
    return producto.disponible
        ? Icons.check_circle_outline
        : Icons.remove_circle_outline;
  }

  Widget _circuloDecorativo(double tamano, Color color) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  Widget _insigniaEstado() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: _colorEstado(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_iconoEstado(), size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            _textoEstado(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cabecera(double espacioSuperior, double diametro) {
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.fondo, AppColors.primarioClaro],
                ),
              ),
            ),
          ),
          Positioned(
            top: -60,
            right: -70,
            child: _circuloDecorativo(
              210,
              AppColors.acento.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            bottom: 40,
            left: -55,
            child: _circuloDecorativo(
              130,
              AppColors.primario.withValues(alpha: 0.08),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.only(top: espacioSuperior, bottom: 26),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.85, end: 1),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutBack,
                    builder: (context, escala, hijo) =>
                        Transform.scale(scale: escala, child: hijo),
                    child: SizedBox(
                      width: diametro + 70,
                      height: diametro,
                      child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: diametro,
                          height: diametro,
                          padding: EdgeInsets.all(diametro * 0.11),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: AppColors.acento.withValues(alpha: 0.55),
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.acento.withValues(alpha: 0.40),
                                blurRadius: 40,
                                spreadRadius: 6,
                              ),
                            ],
                          ),
                          child: ClipOval(child: ProductoImagen(producto.imagen)),
                        ),
                        Positioned(bottom: -14, child: _insigniaEstado()),
                        if (widget.esAdmin && !widget.soloLectura) ...[
                          Positioned(
                            top: 0,
                            left: 0,
                            child: _botonAccion(
                              icono: Icons.mode_edit_outline,
                              tooltip: 'Editar producto',
                              color: AppColors.primario,
                              onPressed: _editar,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: _botonAccion(
                              icono: Icons.delete_outline,
                              tooltip: 'Eliminar producto',
                              color: Theme.of(context).colorScheme.error,
                              onPressed: _eliminar,
                            ),
                          ),
                        ],
                      ],
                    ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Text(
                      producto.nombre,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textoPrincipal,
                      ),
                    ),
                  ),
                  if (producto.categorias.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      children: [
                        for (final categoria in producto.categorias)
                          Chip(
                            label: Text(
                              categoria,
                              style: const TextStyle(fontSize: 12),
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: Colors.white,
                            side: BorderSide.none,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- Hoja con la información ----

  Widget _bloque(IconData icono, String titulo, String texto) {
    if (texto.trim().isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm + 4),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primarioClaro,
              child: Icon(icono, size: 20, color: AppColors.primario),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    texto,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textoPrincipal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Botón circular blanco con sombra (editar / eliminar).
  Widget _botonAccion({
    required IconData icono,
    required String tooltip,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icono, color: color),
      ),
    );
  }

  Widget _hoja() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        color: AppColors.fondo,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Precio',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textoSecundario,
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      text: '\$${producto.precio.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primario,
                      ),
                      children: const [
                        TextSpan(
                          text: '  MXN',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (widget.esAdmin && !widget.soloLectura)
                Text(
                  'Existencia: ${producto.stock}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textoSecundario,
                  ),
                )
              else if (_puedeComprar)
                Text(
                  '${producto.stock} piezas',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textoSecundario,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _bloque(
            Icons.description_outlined,
            'Descripción',
            producto.descripcion,
          ),
          _bloque(Icons.favorite_border, 'Para qué sirve', producto.funcion),
          _bloque(Icons.science_outlined, 'Propiedades', producto.propiedades),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Información orientativa. Consulta las indicaciones del producto '
            'y de un profesional de salud.',
            style: TextStyle(color: AppColors.textoSecundario, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ---- Barra inferior de compra ----

  Widget _barraCompra() {
    final etiqueta = widget.soloLectura
        ? 'Sin conexión'
        : !producto.disponible
        ? 'Agotado'
        : 'Agregar · \$${(producto.precio * cantidad).toStringAsFixed(2)}';

    return Material(
      color: Colors.white,
      elevation: 12,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm + 2,
            AppSpacing.md,
            AppSpacing.sm + 2,
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.primario.withValues(alpha: 0.3),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _puedeComprar && cantidad > 1
                          ? () => setState(() => cantidad--)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Text(
                      '$cantidad',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: _puedeComprar && cantidad < producto.stock
                          ? () => setState(() => cantidad++)
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _puedeComprar ? _agregarAlCarrito : null,
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: Text(etiqueta),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final espacioSuperior =
        MediaQuery.of(context).padding.top + kToolbarHeight;
    // La imagen se adapta a la altura de la pantalla para que los datos
    // se vean sin tanto scroll.
    final diametro = (MediaQuery.of(context).size.height * 0.2)
        .clamp(120.0, 170.0)
        .toDouble();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.primarioClaro,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primario,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        actions: [if (!widget.esAdmin) const CarritoIcono(color: AppColors.primario)],
      ),
      bottomNavigationBar: widget.esAdmin ? null : _barraCompra(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _cabecera(espacioSuperior, diametro)),
          SliverFillRemaining(hasScrollBody: false, child: _hoja()),
        ],
      ),
    );
  }
}