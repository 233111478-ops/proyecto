import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/producto.dart';
import 'producto_repository.dart';

/// El catálogo publicado se obtiene únicamente de Firestore.
class ProductoRepositoryFirebase implements ProductoRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _productos =>
      _db.collection('productos');

  @override
  Future<List<Producto>> obtenerProductos() async {
    final documentos = await _productos.get();
    return documentos.docs
        .where((doc) => doc.data()['eliminado'] != true)
        .map((doc) => Producto.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> _verificarAdministrador() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Inicia sesión como administrador');
    final admin = await _db.collection('admins').doc(uid).get();
    if (admin.data()?['rol'] != 'admin') {
      throw StateError('No tienes permisos para administrar productos');
    }
  }

  @override
  Future<void> agregarProducto(Producto producto) async {
    await _verificarAdministrador();
    await _productos.add(producto.toMap());
  }

  @override
  Future<void> editarProducto(Producto producto) async {
    await _verificarAdministrador();
    await _productos.doc(producto.clave).set(producto.toMap());
  }

  @override
  Future<void> eliminarProducto(Producto producto) async {
    await _verificarAdministrador();
    // Conserva la baja en Firestore y la excluye de las consultas del catálogo.
    await _productos.doc(producto.clave).set({'eliminado': true});
  }
}
