import '../models/producto.dart';
import 'producto_repository.dart';
import 'productos_neolife.dart';

/// Implementación con datos locales (lista fija en productos_neolife.dart).
class ProductoRepositoryLocal implements ProductoRepository {
  final List<Producto> _productos = List.of(productosNeoLife);
  int _siguienteId = 0;
  @override
  Future<List<Producto>> obtenerProductos() async =>
      List.unmodifiable(_productos);

  @override
  Future<void> agregarProducto(Producto producto) async {
    _productos.add(
      Producto.fromMap('local-${_siguienteId++}', producto.toMap()),
    );
  }

  @override
  Future<void> editarProducto(Producto producto) async {
    final indice = _productos.indexWhere((p) => p.clave == producto.clave);
    if (indice < 0) throw StateError('Producto no encontrado');
    _productos[indice] = producto;
  }

  @override
  Future<void> eliminarProducto(Producto producto) async {
    _productos.removeWhere((p) => p.clave == producto.clave);
  }
}
