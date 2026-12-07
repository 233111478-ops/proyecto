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
  final _cuponCtrl = TextEditingController();

  String _metodoPago = 'Efectivo';
  Cupon? _cupon;
  String? _errorCupon;
  String? _error;
  bool _validandoCupon = false;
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
    _cuponCtrl.dispose();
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

  Future<void> _aplicarCupon() async {
    final codigo = _cuponCtrl.text.trim();
    if (codigo.isEmpty) {
      setState(() => _errorCupon = 'Escribe tu código');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _validandoCupon = true;
      _errorCupon = null;
    });
    try {
      final cupon = await _pedidos.buscarCupon(codigo);
      if (!mounted) return;
      setState(() {
        _cupon = cupon;
        if (cupon == null) {
          _errorCupon = 'El código no existe o ya no está vigente';
        }
      });
    } catch (e) {
      debugPrint('Error al validar el cupón: $e');
      if (!mounted) return;
      setState(() => _errorCupon = 'No se pudo validar. Intenta de nuevo');
    } finally {
      if (mounted) setState(() => _validandoCupon = false);
    }
  }

  void _quitarCupon() {
    setState(() {
      _cupon = null;
      _errorCupon = null;
      _cuponCtrl.clear();
    });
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

    final subtotal = carrito.total;
    final descuento = _cupon?.descuentoSobre(subtotal) ?? 0;
    final telefono = _telefonoCtrl.text.trim();
    final pedido = Pedido(
      uid: uid,
      nombreCliente: _nombreCtrl.text.trim(),
      telefono: telefono,
      metodoPago: _metodoPago,
      notas: _notasCtrl.text.trim(),
      cupon: _cupon?.codigo ?? '',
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
      subtotal: subtotal,
      descuento: descuento,
      total: subtotal - descuento,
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

  String _dinero(double valor) => '\$${valor.toStringAsFixed(2)}';

  Widget _filaResumen(String etiqueta, String valor, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: TextStyle(color: color)),
          Text(valor, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  Widget _bloqueCupon() {
    if (_cupon != null) {
      return Card(
        color: AppColors.primarioClaro,
        child: ListTile(
          leading: const Icon(Icons.sell_outlined, color: AppColors.primario),
          title: Text('Cupón ${_cupon!.codigo}'),
          subtitle: Text(
            '${_cupon!.porcentaje.toStringAsFixed(0)}% de descuento aplicado',
          ),
          trailing: IconButton(
            tooltip: 'Quitar cupón',
            icon: const Icon(Icons.close),
            onPressed: _enviando ? null : _quitarCupon,
          ),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _cuponCtrl,
            enabled: !_enviando,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: '¿Tienes un cupón?',
              prefixIcon: const Icon(Icons.sell_outlined),
              errorText: _errorCupon,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: OutlinedButton(
            onPressed: (_validandoCupon || _enviando) ? null : _aplicarCupon,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              foregroundColor: AppColors.primario,
            ),
            child: _validandoCupon
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Aplicar'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<Carrito>();
    final subtotal = carrito.total;
    final descuento = _cupon?.descuentoSobre(subtotal) ?? 0;
    final total = subtotal - descuento;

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
            _bloqueCupon(),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    _filaResumen(
                      'Subtotal (${carrito.totalArticulos} artículos)',
                      _dinero(subtotal),
                    ),
                    if (descuento > 0)
                      _filaResumen(
                        'Descuento',
                        '-${_dinero(descuento)}',
                        color: Colors.green.shade700,
                      ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_dinero(total)} MXN',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primario,
                          ),
                        ),
                      ],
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