import 'package:flutter/foundation.dart';

import 'package:biophysique/models/producto.dart';

/// Un producto dentro del carrito con su cantidad.
class ItemCarrito {
  final Producto producto;
  int cantidad;

  ItemCarrito({required this.producto, this.cantidad = 1});

  double get subtotal => producto.precio * cantidad;
}

/// Estado compartido del carrito. Se entrega a toda la app con
/// ChangeNotifierProvider en main.dart. Se guarda por id de producto.
class Carrito extends ChangeNotifier {
  final Map<String, ItemCarrito> _items = {};

  List<ItemCarrito> get items => _items.values.toList();
  bool get estaVacio => _items.isEmpty;
  int get totalArticulos =>
      _items.values.fold(0, (suma, item) => suma + item.cantidad);
  double get total =>
      _items.values.fold(0.0, (suma, item) => suma + item.subtotal);

  /// Agrega unidades sin pasar de la existencia del producto.
  /// Regresa false si ya no hay más piezas disponibles.
  bool agregar(Producto producto, {int cantidad = 1}) {
    final existente = _items[producto.id];
    final actual = existente?.cantidad ?? 0;
    if (actual + cantidad > producto.stock) return false;

    if (existente != null) {
      existente.cantidad += cantidad;
    } else {
      _items[producto.id] = ItemCarrito(producto: producto, cantidad: cantidad);
    }
    notifyListeners();
    return true;
  }

  void incrementar(Producto producto) => agregar(producto);

  void disminuir(Producto producto) {
    final item = _items[producto.id];
    if (item == null) return;
    if (item.cantidad > 1) {
      item.cantidad--;
    } else {
      _items.remove(producto.id);
    }
    notifyListeners();
  }

  void eliminar(Producto producto) {
    _items.remove(producto.id);
    notifyListeners();
  }

  void vaciar() {
    _items.clear();
    notifyListeners();
  }
}
