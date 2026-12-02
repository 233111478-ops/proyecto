import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/producto_repository.dart';
import '../../models/producto.dart';
import '../auth/auth_service.dart';
import '../carrito/carrito.dart';

class ProductoFormScreen extends StatefulWidget {
  const ProductoFormScreen({super.key, this.producto});
  final Producto? producto;

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _campos;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    _campos = {
      'Nombre': TextEditingController(text: p?.nombre),
      'Descripción': TextEditingController(text: p?.descripcion),
      'Para qué sirve': TextEditingController(text: p?.funcion),
      'Propiedades': TextEditingController(text: p?.propiedades),
      'Precio (MXN)': TextEditingController(text: p?.precio.toStringAsFixed(2)),
      'Imagen': TextEditingController(text: p?.imagen),
      'Categorías': TextEditingController(text: p?.categorias.join(', ')),
    };
  }

  @override
  void dispose() {
    for (final campo in _campos.values) {
      campo.dispose();
    }
    super.dispose();
  }

  String _texto(String campo) => _campos[campo]!.text.trim();

  Future<void> _guardar() async {
    if (_guardando || !_form.currentState!.validate()) return;
    if (context.read<AuthService>().usuarioActual?.esAdministrador != true) {
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    final producto = Producto(
      id: widget.producto?.clave ?? '',
      nombre: _texto('Nombre'),
      descripcion: _texto('Descripción'),
      funcion: _texto('Para qué sirve'),
      propiedades: _texto('Propiedades'),
      precio: double.parse(_texto('Precio (MXN)').replaceAll(',', '.')),
      imagen: _texto('Imagen'),
      categorias: _texto('Categorías')
          .split(',')
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toSet()
          .toList(),
    );
    try {
      final repositorio = context.read<ProductoRepository>();
      if (widget.producto == null) {
        await repositorio.agregarProducto(producto);
      } else {
        await repositorio.editarProducto(producto);
      }
      if (!mounted) return;
      // Evita conservar el precio anterior en el carrito de esta sesión.
      if (widget.producto != null) {
        context.read<Carrito>().eliminar(widget.producto!);
      }
      Navigator.pop(context, producto);
    } catch (_) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = 'No se pudo guardar. Revisa tu conexión y los permisos e intenta de nuevo.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin =
        context.watch<AuthService>().usuarioActual?.esAdministrador == true;
    return PopScope(
      canPop: !_guardando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.producto == null ? 'Añadir producto' : 'Editar producto',
          ),
        ),
        body: !admin
            ? const Center(child: Text('Acceso exclusivo para administradores'))
            : Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final campo in _campos.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TextFormField(
                          controller: campo.value,
                          enabled: !_guardando,
                          maxLines:
                              [
                                'Descripción',
                                'Para qué sirve',
                                'Propiedades',
                              ].contains(campo.key)
                              ? 3
                              : 1,
                          keyboardType: campo.key == 'Precio (MXN)'
                              ? const TextInputType.numberWithOptions(
                                  decimal: true,
                                )
                              : TextInputType.text,
                          decoration: InputDecoration(
                            labelText: campo.key,
                            helperText: campo.key == 'Imagen'
                                ? 'URL https:// o ruta img/productos/... (opcional)'
                                : campo.key == 'Categorías'
                                ? 'Separadas por comas: Digestión, Relajación, Defensas, Articulaciones'
                                : null,
                            helperMaxLines: 3,
                          ),
                          validator: (valor) {
                            final texto = valor?.trim() ?? '';
                            if (campo.key == 'Categorías' ||
                                campo.key == 'Imagen') {
                              return null;
                            }
                            if (texto.isEmpty) return 'Completa este campo';
                            if (campo.key == 'Precio (MXN)') {
                              final precio = double.tryParse(
                                texto.replaceAll(',', '.'),
                              );
                              if (precio == null ||
                                  !precio.isFinite ||
                                  precio <= 0) {
                                return 'Ingresa un precio mayor que cero';
                              }
                            }
                            return null;
                          },
                        ),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(_error!),
                      ),
                    ElevatedButton.icon(
                      onPressed: _guardando ? null : _guardar,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(
                        _guardando ? 'Guardando...' : 'Guardar producto',
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
