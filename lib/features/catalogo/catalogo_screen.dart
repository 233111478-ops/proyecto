import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/carrito_icono.dart';
import 'package:biophysique/core/widgets/producto_imagen.dart';
import 'package:biophysique/data/auth_repository.dart';
import 'package:biophysique/data/producto_repository.dart';
import 'package:biophysique/data/productos_neolife.dart';
import 'package:biophysique/features/carrito/carrito.dart';
import 'package:biophysique/models/producto.dart';

import 'detalle_producto_screen.dart';
import 'producto_form_screen.dart';

class CatalogoScreen extends StatefulWidget {
  final String? categoriaInicial;

  const CatalogoScreen({super.key, this.categoriaInicial});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final ProductoRepository _repository = ProductoRepository();
  final AuthRepository _auth = AuthRepository();

  List<Producto> _productos = [];
  bool cargando = true;
  bool esAdmin = false;

  /// true cuando Firestore falló y se muestra la lista guardada en la app.
  bool usandoLocal = false;

  final TextEditingController _busquedaCtrl = TextEditingController();
  String busqueda = '';
  String? categoriaSeleccionada;

  bool get _puedeAdministrar => esAdmin && !usandoLocal;

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    categoriaSeleccionada = widget.categoriaInicial;
    _cargarProductos();
    _verificarAdmin();
  }

  Future<void> _verificarAdmin() async {
    try {
      final admin = await _auth.esAdmin();
      if (!mounted) return;
      setState(() => esAdmin = admin);
    } catch (e) {
      debugPrint('No se pudo verificar el rol: $e');
    }
  }

  /// Primero intenta Firestore; si falla, usa el catálogo local (solo lectura).
  Future<void> _cargarProductos() async {
    setState(() => cargando = true);
    try {
      final productos = await _repository.obtenerProductos();
      if (!mounted) return;
      setState(() {
        _productos = productos;
        usandoLocal = false;
      });
    } catch (e) {
      debugPrint('Error al cargar los productos: $e');
      if (!mounted) return;
      setState(() {
        _productos = List.of(productosNeoLife);
        usandoLocal = true;
      });
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  Future<void> _nuevoProducto() async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const ProductoFormScreen()),
    );
    if (cambio == true && mounted) {
      _cargarProductos();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Producto creado')));
    }
  }

  Future<void> _abrirDetalle(Producto producto) async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleProductoScreen(
          producto: producto,
          esAdmin: esAdmin,
          soloLectura: usandoLocal,
        ),
      ),
    );
    // El detalle regresa true si se editó o eliminó el producto.
    if (cambio == true && mounted) _cargarProductos();
  }

  void _agregarRapido(Producto producto) {
    final agregado = context.read<Carrito>().agregar(producto);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            agregado
                ? '${producto.nombre} se agregó al carrito'
                : 'Ya agregaste todas las piezas disponibles',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  List<Producto> get productosFiltrados {
    return _productos.where((producto) {
      final coincideTexto = producto.nombre.toLowerCase().contains(
        busqueda.toLowerCase(),
      );
      final coincideCategoria =
          categoriaSeleccionada == null ||
          producto.categorias.contains(categoriaSeleccionada);
      return coincideTexto && coincideCategoria;
    }).toList();
  }

  /// Barra de búsqueda en forma de píldora, con botón para borrar y contador.
  Widget _barraBusqueda() {
    final total = productosFiltrados.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primario.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _busquedaCtrl,
              textInputAction: TextInputAction.search,
              onChanged: (texto) => setState(() => busqueda = texto),
              decoration: InputDecoration(
                hintText: 'Buscar en el catálogo',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                prefixIcon: const Padding(
                  padding: EdgeInsets.all(6),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primario,
                    child: Icon(Icons.search, size: 20, color: Colors.white),
                  ),
                ),
                suffixIcon: busqueda.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Borrar búsqueda',
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () {
                          _busquedaCtrl.clear();
                          setState(() => busqueda = '');
                        },
                      ),
              ),
            ),
          ),
          if (!cargando)
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 6),
              child: Text(
                '$total ${total == 1 ? 'producto' : 'productos'}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textoSecundario,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chipCategoria(String etiqueta, String? valor) {
    final seleccionado = categoriaSeleccionada == valor;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(etiqueta),
        selected: seleccionado,
        selectedColor: AppColors.primario,
        labelStyle: TextStyle(
          color: seleccionado ? Colors.white : AppColors.textoPrincipal,
          fontWeight: FontWeight.w600,
        ),
        showCheckmark: false,
        onSelected: (_) => setState(() => categoriaSeleccionada = valor),
      ),
    );
  }

  Widget _insignia(bool disponible) {
    final color = disponible ? Colors.green.shade700 : Colors.red.shade700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        disponible ? 'Disponible' : 'Agotado',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _tarjetaProducto(Producto producto) {
    final puedeAgregar = !usandoLocal && producto.disponible && !esAdmin;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _abrirDetalle(producto),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: ProductoImagen(producto.imagen),
                    ),
                  ),
                  if (!usandoLocal)
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: _insignia(producto.disponible),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                producto.nombre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textoPrincipal,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 6, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '\$${producto.precio.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.primario,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (esAdmin)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        '${producto.stock} pzas',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textoSecundario,
                        ),
                      ),
                    )
                  else
                    IconButton.filled(
                    tooltip: 'Agregar al carrito',
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primario,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: puedeAgregar
                        ? () => _agregarRapido(producto)
                        : null,
                    icon: const Icon(Icons.add_shopping_cart, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avisoSinConexion() {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      padding: const EdgeInsets.only(left: 12, right: 4),
      decoration: BoxDecoration(
        color: AppColors.acento.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, size: 18, color: AppColors.primario),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(
            child: Text(
              'Sin conexión: mostrando el catálogo guardado en la app',
              style: TextStyle(fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: _cargarProductos,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    final lista = productosFiltrados;
    if (lista.isEmpty) {
      return Center(
        child: Text(
          categoriaSeleccionada == null && busqueda.isEmpty
              ? 'Aún no hay productos en el catálogo'
              : 'No se encontraron productos',
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        96,
      ),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: lista.length,
      itemBuilder: (context, index) => _tarjetaProducto(lista[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo NeoLife'),
        actions: [if (!esAdmin) const CarritoIcono()],
      ),
      floatingActionButton: _puedeAdministrar
          ? FloatingActionButton.extended(
              onPressed: _nuevoProducto,
              icon: const Icon(Icons.add_box_outlined),
              label: const Text('Nuevo producto'),
            )
          : null,
      body: Column(
        children: [
          _barraBusqueda(),
          if (usandoLocal) _avisoSinConexion(),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                _chipCategoria('Todas', null),
                for (final categoria in Producto.categoriasDisponibles)
                  _chipCategoria(categoria, categoria),
              ],
            ),
          ),
          Expanded(child: _contenido()),
        ],
      ),
    );
  }
}