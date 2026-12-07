import 'package:flutter/material.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/data/auth_repository.dart';
import 'package:biophysique/data/pedido_repository.dart';
import 'package:biophysique/models/pedido.dart';

/// Historial de compras del cliente con sesión abierta.
class HistorialPedidosScreen extends StatefulWidget {
  const HistorialPedidosScreen({super.key});

  @override
  State<HistorialPedidosScreen> createState() => _HistorialPedidosScreenState();
}

class _HistorialPedidosScreenState extends State<HistorialPedidosScreen> {
  final AuthRepository _auth = AuthRepository();
  final PedidoRepository _repository = PedidoRepository();

  List<Pedido> _pedidos = [];
  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final uid = _auth.usuarioActual?.uid;
    if (uid == null) {
      setState(() {
        cargando = false;
        error = 'Inicia sesión para ver tus pedidos';
      });
      return;
    }
    setState(() {
      cargando = true;
      error = null;
    });
    try {
      final pedidos = await _repository.obtenerMisPedidos(uid);
      if (!mounted) return;
      setState(() => _pedidos = pedidos);
    } catch (e) {
      debugPrint('Error al cargar los pedidos: $e');
      if (!mounted) return;
      setState(() => error = 'No se pudieron cargar tus pedidos');
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  String _dinero(double valor) => '\$${valor.toStringAsFixed(2)}';

  Widget _tarjetaPedido(Pedido pedido) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: const CircleAvatar(
          backgroundColor: AppColors.primarioClaro,
          child: Icon(Icons.receipt_long_outlined, color: AppColors.primario),
        ),
        title: Text(
          'Pedido #${pedido.folio}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${pedido.fechaTexto} · ${pedido.totalArticulos} artículos · '
          '${pedido.metodoPago}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Text(
          _dinero(pedido.total),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primario,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          for (final item in pedido.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('${item.cantidad} × ${item.nombre}')),
                  Text(_dinero(item.subtotal)),
                ],
              ),
            ),
          const Divider(),
          if (pedido.descuento > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Cupón ${pedido.cupon}'),
                Text(
                  '-${_dinero(pedido.descuento)}',
                  style: TextStyle(color: Colors.green.shade700),
                ),
              ],
            ),
          if (pedido.notas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Notas: ${pedido.notas}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textoSecundario,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (cargando) return const Center(child: CircularProgressIndicator());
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
    if (_pedidos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 80,
                color: AppColors.textoSecundario,
              ),
              const SizedBox(height: AppSpacing.md),
              const Text(
                'Aún no tienes pedidos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text('Cuando hagas uno, aparecerá aquí.'),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/catalogo'),
                icon: const Icon(Icons.storefront),
                label: const Text('Ver catálogo'),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: _pedidos.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) => _tarjetaPedido(_pedidos[index]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis pedidos')),
      body: _contenido(),
    );
  }
}