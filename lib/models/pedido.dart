import 'package:cloud_firestore/cloud_firestore.dart';

/// Un producto dentro de un pedido. Guarda una copia del nombre y el precio
/// del momento, para que el historial no cambie si luego editan el producto.
class ItemPedido {
  final String productoId;
  final String nombre;
  final double precio;
  final int cantidad;

  const ItemPedido({
    required this.productoId,
    required this.nombre,
    required this.precio,
    required this.cantidad,
  });

  double get subtotal => precio * cantidad;

  Map<String, dynamic> toMap() => {
    'productoId': productoId,
    'nombre': nombre,
    'precio': precio,
    'cantidad': cantidad,
  };

  factory ItemPedido.fromMap(Map<String, dynamic> datos) => ItemPedido(
    productoId: datos['productoId'] as String? ?? '',
    nombre: datos['nombre'] as String? ?? 'Producto',
    precio: (datos['precio'] as num?)?.toDouble() ?? 0,
    cantidad: (datos['cantidad'] as num?)?.toInt() ?? 0,
  );
}

/// Cupón de descuento guardado en `cupones/{CODIGO}`.
class Cupon {
  final String codigo;
  final double porcentaje;

  const Cupon({required this.codigo, required this.porcentaje});

  double descuentoSobre(double subtotal) =>
      double.parse((subtotal * porcentaje / 100).toStringAsFixed(2));
}

/// Pedido guardado en `pedidos/{id}`, ligado al cliente por su [uid].
class Pedido {
  final String id;
  final String uid;
  final String nombreCliente;
  final String telefono;
  final String metodoPago;
  final String notas;
  final String cupon;
  final List<ItemPedido> items;
  final double subtotal;
  final double descuento;
  final double total;
  final DateTime fecha;

  const Pedido({
    this.id = '',
    required this.uid,
    required this.nombreCliente,
    required this.telefono,
    required this.metodoPago,
    this.notas = '',
    this.cupon = '',
    required this.items,
    required this.subtotal,
    this.descuento = 0,
    required this.total,
    required this.fecha,
  });

  int get totalArticulos => items.fold(0, (suma, item) => suma + item.cantidad);

  String get folio =>
      id.length <= 6 ? id.toUpperCase() : id.substring(id.length - 6).toUpperCase();

  String get fechaTexto {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(fecha.day)}/${dos(fecha.month)}/${fecha.year} '
        '${dos(fecha.hour)}:${dos(fecha.minute)}';
  }

  /// La fecha la pone el servidor, para que los reportes no dependan
  /// del reloj del teléfono.
  Map<String, dynamic> toMap() => {
    'uid': uid,
    'nombreCliente': nombreCliente,
    'telefono': telefono,
    'metodoPago': metodoPago,
    'notas': notas,
    'cupon': cupon,
    'items': items.map((item) => item.toMap()).toList(),
    'subtotal': subtotal,
    'descuento': descuento,
    'total': total,
    'fecha': FieldValue.serverTimestamp(),
  };

  factory Pedido.fromMap(String id, Map<String, dynamic> datos) {
    final lista = datos['items'];
    return Pedido(
      id: id,
      uid: datos['uid'] as String? ?? '',
      nombreCliente: datos['nombreCliente'] as String? ?? '',
      telefono: datos['telefono'] as String? ?? '',
      metodoPago: datos['metodoPago'] as String? ?? 'Efectivo',
      notas: datos['notas'] as String? ?? '',
      cupon: datos['cupon'] as String? ?? '',
      items: lista is List
          ? lista
                .whereType<Map<String, dynamic>>()
                .map(ItemPedido.fromMap)
                .toList()
          : <ItemPedido>[],
      subtotal: (datos['subtotal'] as num?)?.toDouble() ?? 0,
      descuento: (datos['descuento'] as num?)?.toDouble() ?? 0,
      total: (datos['total'] as num?)?.toDouble() ?? 0,
      fecha: (datos['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}