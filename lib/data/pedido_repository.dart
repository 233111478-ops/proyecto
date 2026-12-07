import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:biophysique/models/pedido.dart';

/// Error con un mensaje listo para mostrar (por ejemplo, falta de existencias).
class PedidoException implements Exception {
  final String mensaje;
  const PedidoException(this.mensaje);

  @override
  String toString() => mensaje;
}

class PedidoRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _pedidos =>
      _db.collection('pedidos');
  CollectionReference<Map<String, dynamic>> get _productos =>
      _db.collection('productos');
  CollectionReference<Map<String, dynamic>> get _cupones =>
      _db.collection('cupones');

  /// Guarda el pedido y descuenta las existencias en una sola transacción:
  /// o se hace todo, o no se hace nada.
  Future<void> crearPedido(Pedido pedido) async {
    await _db.runTransaction((transaccion) async {
      // En una transacción, primero se leen todos los documentos...
      final existencias = <String, int>{};
      for (final item in pedido.items) {
        final doc = await transaccion.get(_productos.doc(item.productoId));
        if (!doc.exists) {
          throw PedidoException('"${item.nombre}" ya no está disponible');
        }
        final stock = (doc.data()?['stock'] as num?)?.toInt() ?? 0;
        if (stock < item.cantidad) {
          throw PedidoException(
            stock == 0
                ? '"${item.nombre}" se agotó'
                : 'Solo quedan $stock pieza(s) de "${item.nombre}"',
          );
        }
        existencias[item.productoId] = stock;
      }

      // ...y después se escribe.
      for (final item in pedido.items) {
        transaccion.update(_productos.doc(item.productoId), {
          'stock': existencias[item.productoId]! - item.cantidad,
        });
      }
      transaccion.set(_pedidos.doc(), pedido.toMap());
    });
  }

  /// Historial del cliente. Se ordena aquí y no en Firestore para no
  /// necesitar un índice compuesto.
  Future<List<Pedido>> obtenerMisPedidos(String uid) async {
    final snapshot = await _pedidos.where('uid', isEqualTo: uid).get();
    final lista = snapshot.docs
        .map((doc) => Pedido.fromMap(doc.id, doc.data()))
        .toList();
    lista.sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }

  /// Ventas desde una fecha (solo administradores, según las reglas).
  Future<List<Pedido>> obtenerVentasDesde(DateTime desde) async {
    final snapshot = await _pedidos
        .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(desde))
        .get();
    return snapshot.docs
        .map((doc) => Pedido.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// Busca un cupón por su código (el ID del documento). Regresa null si no
  /// existe o no está activo.
  Future<Cupon?> buscarCupon(String codigo) async {
    final doc = await _cupones.doc(codigo.trim().toUpperCase()).get();
    final datos = doc.data();
    if (!doc.exists || datos == null || datos['activo'] != true) return null;
    final porcentaje = (datos['porcentaje'] as num?)?.toDouble() ?? 0;
    if (porcentaje <= 0 || porcentaje > 90) return null;
    return Cupon(codigo: doc.id, porcentaje: porcentaje);
  }
}