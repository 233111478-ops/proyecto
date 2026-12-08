import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/data/auth_repository.dart';
import 'package:biophysique/data/pedido_repository.dart';
import 'package:biophysique/features/carrito/carrito.dart';
import 'package:biophysique/models/pedido.dart';

/// Captura los datos del pedido y lo guarda en Firestore.
class PedidoScreen extends StatefulWidget {
  const PedidoScreen({super.key});

  @override
  State<PedidoScreen> createState() => _PedidoScreenState();
}

class _PedidoScreenState extends State<PedidoScreen> {
  final AuthRepository _auth = AuthRepository();
  final PedidoRepository _pedidos = PedidoRepository();
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  String _metodoPago = 'Efectivo';
  String? _error;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _nombreCtrl.text = _auth.usuarioActual?.displayName ?? '';
    _precargarPerfil();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _telefonoCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  /// Si el cliente ya compró antes, su teléfono viene de `usuarios/{uid}`.
  Future<void> _precargarPerfil() async {
    try {
      final perfil = await _auth.obtenerPerfil();
      if (!mounted || perfil == null) return;
      if (_nombreCtrl.text.trim().isEmpty) _nombreCtrl.text = perfil.nombre;
      if (_telefonoCtrl.text.trim().isEmpty) {
        _telefonoCtrl.text = perfil.telefono;
      }
    } catch (e) {
      debugPrint('No se pudo cargar el perfil: $e');
    }
  }

  String? _validarNombre(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Escribe tu nombre';
    if (texto.length < 3) return 'El nombre es muy corto';
    return null;
  }

  String? _validarTelefono(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Escribe tu teléfono';
    if (texto.length != 10) return 'El teléfono debe tener 10 dígitos';
    return null;
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final carrito = context.read<Carrito>();
    final uid = _auth.usuarioActual?.uid;
    if (uid == null) {
      setState(() => _error = 'Inicia sesión para enviar tu pedido');
      return;
    }
    if (carrito.estaVacio) {
      setState(() => _error = 'Tu carrito está vacío');
      return;
    }

    final telefono = _telefonoCtrl.text.trim();
    final pedido = Pedido(
      uid: uid,
      nombreCliente: _nombreCtrl.text.trim(),
      telefono: telefono,
      metodoPago: _metodoPago,
      notas: _notasCtrl.text.trim(),
      items: carrito.items
          .map(
            (item) => ItemPedido(
              productoId: item.producto.id,
              nombre: item.producto.nombre,
              precio: item.producto.precio,
              cantidad: item.cantidad,
            ),
          )
          .toList(),
      total: carrito.total,
      fecha: DateTime.now(),
    );

    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      await _pedidos.crearPedido(pedido);
      try {
        await _auth.actualizarTelefono(telefono);
      } catch (e) {
        debugPrint('No se pudo guardar el teléfono: $e');
      }
      if (!mounted) return;
      carrito.vaciar();
      Navigator.pop(context, true);
    } on PedidoException catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } catch (e) {
      debugPrint('Error al enviar el pedido: $e');
      if (mounted) {
        setState(
          () => _error =
              'No se pudo enviar el pedido. Revisa tu conexión e intenta de nuevo',
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<Carrito>();

    return PopScope(
      canPop: !_enviando,
      child: Scaffold(
        appBar: AppBar(title: const Text('Confirmar pedido')),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Tus datos',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: _nombreCtrl,
                    enabled: !_enviando,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: _validarNombre,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _telefonoCtrl,
                    enabled: !_enviando,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Teléfono (10 dígitos)',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: _validarTelefono,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _notasCtrl,
                    enabled: !_enviando,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notas para el doctor (opcional)',
                      prefixIcon: Icon(Icons.notes),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Método de pago',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textoPrincipal,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'Efectivo',
                  label: Text('Efectivo'),
                  icon: Icon(Icons.payments_outlined),
                ),
                ButtonSegment(
                  value: 'Tarjeta',
                  label: Text('Tarjeta'),
                  icon: Icon(Icons.credit_card),
                ),
              ],
              selected: {_metodoPago},
              onSelectionChanged: _enviando
                  ? null
                  : (seleccion) =>
                        setState(() => _metodoPago = seleccion.first),
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Se registra para el control de ventas del negocio.',
              style: TextStyle(fontSize: 12, color: AppColors.textoSecundario),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total (${carrito.totalArticulos} artículos)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '\$${carrito.total.toStringAsFixed(2)} MXN',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primario,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: (_enviando || carrito.estaVacio) ? null : _enviar,
              icon: _enviando
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(
                _enviando ? 'Enviando...' : 'Enviar pedido',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}