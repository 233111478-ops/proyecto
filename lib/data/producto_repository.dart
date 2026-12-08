import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:biophysique/models/producto.dart';

class ProductoRepository {
  final CollectionReference<Map<String, dynamic>> _productos =
      FirebaseFirestore.instance.collection('productos');

  // Consultar
  Future<List<Producto>> obtenerProductos() async {
    final snapshot = await _productos
        .orderBy('nombre')
        .get()
        .timeout(const Duration(seconds: 10));
    return snapshot.docs
        .map((doc) => Producto.fromMap(doc.id, doc.data()))
        .toList();
  }

  // Crear
  Future<void> crearProducto(Producto producto) async {
    await _productos.add(producto.toMap());
  }

  // Actualizar
  Future<void> actualizarProducto(Producto producto) async {
    await _productos.doc(producto.id).update(producto.toMap());
  }

  // Eliminar
  Future<void> eliminarProducto(String id) async {
    await _productos.doc(id).delete();
  }
}