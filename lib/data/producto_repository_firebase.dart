import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/producto.dart';
import 'producto_repository.dart';
import 'productos_neolife.dart';

/// Firestore guarda los cambios sobre el catálogo inicial sin migrarlo.
class ProductoRepositoryFirebase implements ProductoRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _productos =>
      _db.collection('productos');

  @override
  Future<List<Producto>> obtenerProductos() async {
    final documentos = await _productos.get();
    final catalogo = {for (final p in productosNeoLife) p.clave: p};
    for (final doc in documentos.docs) {
      final datos = doc.data();
      if (datos['eliminado'] == true) {
        catalogo.remove(doc.id);
      } else {
        catalogo[doc.id] = Producto.fromMap(doc.id, datos);
      }
    }
    return catalogo.values.toList();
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
    // La marca impide que reaparezcan los productos del catálogo inicial.
    await _productos.doc(producto.clave).set({'eliminado': true});
  }
}
