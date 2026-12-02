import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/carrito_icono.dart';
import 'package:biophysique/data/producto_repository.dart';
import 'package:biophysique/features/catalogo/detalle_producto_screen.dart';
import 'package:biophysique/models/producto.dart';

import '../auth/auth_service.dart';
import '../carrito/carrito.dart';
import 'producto_form_screen.dart';
import '../../core/widgets/producto_imagen.dart';

class CatalogoScreen extends StatefulWidget {
  final String? categoriaInicial;

  const CatalogoScreen({super.key, this.categoriaInicial});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  static const List<String> _categorias = [
    'Digestión',
    'Relajación',
    'Defensas',
    'Articulaciones',
  ];

  late Future<List<Producto>> _productos;
  bool _eliminando = false;
  String busqueda = '';
  String? categoriaSeleccionada;

  @override
  void initState() {
    super.initState();
    categoriaSeleccionada = widget.categoriaInicial;
    _productos = context.read<ProductoRepository>().obtenerProductos();
  }

  void _recargar() {
    setState(() {
      _productos = context.read<ProductoRepository>().obtenerProductos();
    });
  }

  Future<Producto?> _abrirFormulario([Producto? producto]) async {
    final guardado = await Navigator.push<Producto>(
      context,
      MaterialPageRoute(builder: (_) => ProductoFormScreen(producto: producto)),
    );
    if (mounted && guardado != null) {
      _recargar();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Producto guardado')));
    }
    return guardado;
  }

  Future<bool> _eliminar(Producto producto) async {
    if (_eliminando) return false;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Eliminar producto'),
        content: Text('¿Eliminar "${producto.nombre}" del catálogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton.icon(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmado != true) return false;
    if (context.read<AuthService>().usuarioActual?.esAdministrador != true) {
      return false;
    }
    setState(() {
      _eliminando = true;
    });
    try {
      await context.read<ProductoRepository>().eliminarProducto(producto);
      if (!mounted) return false;
      context.read<Carrito>().eliminar(producto);
      _recargar();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Producto eliminado')));
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo eliminar. Revisa tu conexión y los permisos.',
            ),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _eliminando = false;
        });
      }
    }
  }

  List<Producto> _filtrar(List<Producto> productos) {
    return productos.where((producto) {
      final coincideTexto = producto.nombre.toLowerCase().contains(
        busqueda.toLowerCase(),
      );
      final coincideCategoria =
          categoriaSeleccionada == null ||
          producto.categorias.contains(categoriaSeleccionada);
      return coincideTexto && coincideCategoria;
    }).toList();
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
        onSelected: (_) {
          setState(() {
            categoriaSeleccionada = valor;
          });
        },
      ),
    );
  }

  Widget _tarjetaProducto(BuildContext context, Producto producto) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetalleProductoScreen(
                producto: producto,
                onEditar: _abrirFormulario,
                onEliminar: _eliminar,
              ),
            ),
          );
        },
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: ProductoImagen(producto.imagen),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                children: [
                  Text(
                    producto.nombre,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '\$${producto.precio.toStringAsFixed(2)} MXN',
                    style: const TextStyle(
                      color: AppColors.primario,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (context
                          .watch<AuthService>()
                          .usuarioActual
                          ?.esAdministrador ==
                      true)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: 'Editar producto',
                          onPressed: _eliminando
                              ? null
                              : () => _abrirFormulario(producto),
                          icon: const Icon(Icons.edit_outlined),
                          color: AppColors.primario,
                        ),
                        IconButton(
                          tooltip: 'Eliminar producto',
                          onPressed: _eliminando
                              ? null
                              : () => _eliminar(producto),
                          icon: const Icon(Icons.delete_outline),
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Ver detalles',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textoSecundario,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo NeoLife'),
        actions: [CarritoIcono()],
      ),
      floatingActionButton:
          context.watch<AuthService>().usuarioActual?.esAdministrador == true
          ? FloatingActionButton.extended(
              onPressed: () => _abrirFormulario(),
              icon: const Icon(Icons.add),
              label: const Text('Añadir producto'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: TextField(
              onChanged: (texto) {
                setState(() {
                  busqueda = texto;
                });
              },
              decoration: const InputDecoration(
                hintText: 'Buscar un producto...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                _chipCategoria('Todas', null),
                for (final categoria in _categorias)
                  _chipCategoria(categoria, categoria),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Producto>>(
              future: _productos,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No se pudieron cargar los productos'),
                        TextButton(
                          onPressed: _recargar,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                final productosFiltrados = _filtrar(snapshot.data ?? []);

                if (productosFiltrados.isEmpty) {
                  return Center(
                    child: Text(
                      categoriaSeleccionada == null
                          ? 'No se encontraron productos'
                          : 'No hay productos en $categoriaSeleccionada',
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.55,
                  ),
                  itemCount: productosFiltrados.length,
                  itemBuilder: (context, index) =>
                      _tarjetaProducto(context, productosFiltrados[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
