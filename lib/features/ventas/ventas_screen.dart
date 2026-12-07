import 'package:flutter/material.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/data/auth_repository.dart';
import 'package:biophysique/data/pedido_repository.dart';
import 'package:biophysique/models/pedido.dart';

/// Reporte de ventas para el administrador (por día y por periodo).
class VentasScreen extends StatefulWidget {
  const VentasScreen({super.key});

  @override
  State<VentasScreen> createState() => _VentasScreenState();
}

class _VentasScreenState extends State<VentasScreen> {
  final AuthRepository _auth = AuthRepository();
  final PedidoRepository _repository = PedidoRepository();

  List<Pedido> _pedidos = [];
  int dias = 7; // 1 = hoy, 7 = última semana, 30 = último mes
  bool cargando = true;
  bool esAdmin = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  Future<void> _iniciar() async {
    try {
      final admin = await _auth.esAdmin();
      if (!mounted) return;
      setState(() => esAdmin = admin);
    } catch (e) {
      debugPrint('No se pudo verificar el rol: $e');
    }
    if (!mounted) return;
    if (!esAdmin) {
      setState(() => cargando = false);
      return;
    }
    await _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      cargando = true;
      error = null;
    });
    try {
      final hoy = DateTime.now();
      final desde = DateTime(
        hoy.year,
        hoy.month,
        hoy.day,
      ).subtract(Duration(days: dias - 1));
      final pedidos = await _repository.obtenerVentasDesde(desde);
      if (!mounted) return;
      setState(() => _pedidos = pedidos);
    } catch (e) {
      debugPrint('Error al cargar las ventas: $e');
      if (!mounted) return;
      setState(() => error = 'No se pudo cargar el reporte');
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  // ---- Cálculos ----

  double get totalVendido => _pedidos.fold(0.0, (s, p) => s + p.total);
  double get totalDescuentos => _pedidos.fold(0.0, (s, p) => s + p.descuento);

  double _totalPorMetodo(String metodo) => _pedidos
      .where((p) => p.metodoPago == metodo)
      .fold(0.0, (s, p) => s + p.total);

  /// Ventas agrupadas por día, de la más reciente a la más antigua.
  List<MapEntry<DateTime, double>> get ventasPorDia {
    final mapa = <DateTime, double>{};
    for (final p in _pedidos) {
      final dia = DateTime(p.fecha.year, p.fecha.month, p.fecha.day);
      mapa[dia] = (mapa[dia] ?? 0) + p.total;
    }
    final lista = mapa.entries.toList();
    lista.sort((a, b) => b.key.compareTo(a.key));
    return lista;
  }

  /// Los 5 productos con más piezas vendidas.
  List<MapEntry<String, int>> get masVendidos {
    final mapa = <String, int>{};
    for (final p in _pedidos) {
      for (final item in p.items) {
        mapa[item.nombre] = (mapa[item.nombre] ?? 0) + item.cantidad;
      }
    }
    final lista = mapa.entries.toList();
    lista.sort((a, b) => b.value.compareTo(a.value));
    return lista.take(5).toList();
  }

  String _dinero(double valor) => '\$${valor.toStringAsFixed(2)}';

  String _diaTexto(DateTime dia) {
    String dos(int n) => n.toString().padLeft(2, '0');
    final hoy = DateTime.now();
    final esHoy =
        dia.year == hoy.year && dia.month == hoy.month && dia.day == hoy.day;
    final texto = '${dos(dia.day)}/${dos(dia.month)}/${dia.year}';
    return esHoy ? 'Hoy · $texto' : texto;
  }

  // ---- Widgets ----

  Widget _tarjetaDato(IconData icono, String titulo, String valor) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, color: AppColors.primario),
              const SizedBox(height: AppSpacing.sm),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textoPrincipal,
                ),
              ),
              Text(titulo, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titulo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.textoPrincipal,
        ),
      ),
    );
  }

  Widget _reporte() {
    if (_pedidos.isEmpty) {
      return const Center(child: Text('No hay ventas en este periodo'));
    }
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            children: [
              _tarjetaDato(
                Icons.attach_money,
                'Total vendido',
                _dinero(totalVendido),
              ),
              _tarjetaDato(
                Icons.shopping_bag_outlined,
                'Pedidos',
                '${_pedidos.length}',
              ),
            ],
          ),
          Row(
            children: [
              _tarjetaDato(
                Icons.payments_outlined,
                'En efectivo',
                _dinero(_totalPorMetodo('Efectivo')),
              ),
              _tarjetaDato(
                Icons.credit_card,
                'Con tarjeta',
                _dinero(_totalPorMetodo('Tarjeta')),
              ),
            ],
          ),
          if (totalDescuentos > 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Descuentos otorgados: ${_dinero(totalDescuentos)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textoSecundario,
                ),
              ),
            ),
          _titulo('Ventas por día'),
          Card(
            child: Column(
              children: [
                for (final dia in ventasPorDia)
                  ListTile(
                    dense: true,
                    title: Text(_diaTexto(dia.key)),
                    trailing: Text(
                      _dinero(dia.value),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primario,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _titulo('Más vendidos'),
          Card(
            child: Column(
              children: [
                for (final producto in masVendidos)
                  ListTile(
                    dense: true,
                    title: Text(producto.key),
                    trailing: Text('${producto.value} pzas'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (cargando) return const Center(child: CircularProgressIndicator());
    if (!esAdmin) {
      return const Center(child: Text('Acceso exclusivo para administradores'));
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _cargar, child: const Text('Reintentar')),
          ],
        ),
      );
    }
    return _reporte();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ventas')),
      body: Column(
        children: [
          if (esAdmin)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('Hoy')),
                    ButtonSegment(value: 7, label: Text('7 días')),
                    ButtonSegment(value: 30, label: Text('30 días')),
                  ],
                  selected: {dias},
                  onSelectionChanged: (seleccion) {
                    setState(() => dias = seleccion.first);
                    _cargar();
                  },
                ),
              ),
            ),
          Expanded(child: _contenido()),
        ],
      ),
    );
  }
}