import 'package:flutter/material.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/core/widgets/producto_imagen.dart';
import 'package:biophysique/data/producto_repository.dart';
import 'package:biophysique/models/producto.dart';

class ProductoFormScreen extends StatefulWidget {
  final Producto? producto;

  const ProductoFormScreen({super.key, this.producto});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProductoRepository _repository = ProductoRepository();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _descripcionCtrl;
  late final TextEditingController _funcionCtrl;
  late final TextEditingController _propiedadesCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _imagenCtrl;
  late final Set<String> _categorias;

  String _vistaPrevia = '';
  bool guardando = false;
  String? error;
  String? errorCategorias;

  bool get esEdicion => widget.producto != null;

  String _precioTexto(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    _nombreCtrl = TextEditingController(text: p?.nombre ?? '');
    _descripcionCtrl = TextEditingController(text: p?.descripcion ?? '');
    _funcionCtrl = TextEditingController(text: p?.funcion ?? '');
    _propiedadesCtrl = TextEditingController(text: p?.propiedades ?? '');
    _precioCtrl = TextEditingController(
      text: p == null ? '' : _precioTexto(p.precio),
    );
    _stockCtrl = TextEditingController(text: p == null ? '' : '${p.stock}');
    _imagenCtrl = TextEditingController(text: p?.imagen ?? '');
    _categorias = {...?p?.categorias};
    _vistaPrevia = _imagenCtrl.text.trim();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _funcionCtrl.dispose();
    _propiedadesCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    _imagenCtrl.dispose();
    super.dispose();
  }

  String? _obligatorio(String? valor, String mensaje) {
    if (valor == null || valor.trim().isEmpty) return mensaje;
    return null;
  }

  void _actualizarVistaPrevia() {
    setState(() => _vistaPrevia = _imagenCtrl.text.trim());
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    final formularioValido = _formKey.currentState!.validate();
    if (_categorias.isEmpty) {
      setState(() => errorCategorias = 'Elige al menos una categoría');
    }
    if (!formularioValido || _categorias.isEmpty) return;

    setState(() {
      guardando = true;
      error = null;
    });

    final producto = Producto(
      id: widget.producto?.id ?? '',
      nombre: _nombreCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      funcion: _funcionCtrl.text.trim(),
      propiedades: _propiedadesCtrl.text.trim(),
      precio: double.parse(_precioCtrl.text.trim().replaceAll(',', '.')),
      stock: int.parse(_stockCtrl.text.trim()),
      imagen: _imagenCtrl.text.trim(),
      categorias: Producto.categoriasDisponibles
          .where(_categorias.contains)
          .toList(),
    );

    try {
      if (esEdicion) {
        await _repository.actualizarProducto(producto);
      } else {
        await _repository.crearProducto(producto);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Error al guardar el producto: $e');
      if (!mounted) return;
      setState(
        () => error = 'No se pudo guardar. Revisa tu conexión o tus permisos',
      );
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  // ---- Widgets ----

  Widget _circuloDecorativo(double tamano, Color color) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  /// Encabezado con la imagen del producto en círculo (vista previa).
  Widget _cabecera() {
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.fondo, AppColors.primarioClaro],
                ),
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -60,
            child: _circuloDecorativo(
              170,
              AppColors.acento.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            bottom: 10,
            left: -45,
            child: _circuloDecorativo(
              100,
              AppColors.primario.withValues(alpha: 0.08),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Column(
                children: [
                  Container(
                    width: 150,
                    height: 150,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: AppColors.acento.withValues(alpha: 0.55),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.acento.withValues(alpha: 0.40),
                          blurRadius: 30,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: ClipOval(child: ProductoImagen(_vistaPrevia)),
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                  Text(
                    esEdicion ? 'Editando producto' : 'Producto nuevo',
                    style: const TextStyle(
                      fontSize: 13,
                      letterSpacing: 0.6,
                      color: AppColors.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Tarjeta con título e ícono para agrupar campos.
  Widget _seccion(IconData icono, String titulo, List<Widget> hijos) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.primarioClaro,
                  child: Icon(icono, size: 18, color: AppColors.primario),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textoPrincipal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ...hijos,
          ],
        ),
      ),
    );
  }

  Widget _espacio() => const SizedBox(height: AppSpacing.md - 4);

  Widget _barraGuardar() {
    return Material(
      color: Colors.white,
      elevation: 12,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm + 2,
            AppSpacing.md,
            AppSpacing.sm + 2,
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: guardando ? null : _guardar,
              icon: guardando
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
                guardando
                    ? 'Guardando...'
                    : esEdicion
                    ? 'Guardar cambios'
                    : 'Crear producto',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorError = Theme.of(context).colorScheme.error;

    return PopScope(
      canPop: !guardando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(esEdicion ? 'Editar producto' : 'Nuevo producto'),
        ),
        bottomNavigationBar: _barraGuardar(),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _cabecera(),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _seccion(Icons.edit_note, 'Información', [
                        TextFormField(
                          controller: _nombreCtrl,
                          enabled: !guardando,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nombre del producto',
                            prefixIcon: Icon(Icons.label_outline),
                          ),
                          validator: (v) => _obligatorio(v, 'Escribe el nombre'),
                        ),
                        _espacio(),
                        TextFormField(
                          controller: _descripcionCtrl,
                          enabled: !guardando,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Descripción',
                            alignLabelWithHint: true,
                          ),
                          validator: (v) =>
                              _obligatorio(v, 'Escribe la descripción'),
                        ),
                        _espacio(),
                        TextFormField(
                          controller: _funcionCtrl,
                          enabled: !guardando,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Para qué sirve',
                            alignLabelWithHint: true,
                          ),
                          validator: (v) => _obligatorio(
                            v,
                            'Escribe para qué sirve el producto',
                          ),
                        ),
                        _espacio(),
                        TextFormField(
                          controller: _propiedadesCtrl,
                          enabled: !guardando,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Propiedades',
                            alignLabelWithHint: true,
                          ),
                          validator: (v) =>
                              _obligatorio(v, 'Escribe las propiedades'),
                        ),
                      ]),
                      _seccion(Icons.sell_outlined, 'Precio e inventario', [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _precioCtrl,
                                enabled: !guardando,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Precio (MXN)',
                                  prefixIcon: Icon(Icons.attach_money),
                                ),
                                validator: (valor) {
                                  final numero = double.tryParse(
                                    (valor ?? '').trim().replaceAll(',', '.'),
                                  );
                                  if (numero == null ||
                                      !numero.isFinite ||
                                      numero <= 0) {
                                    return 'Mayor a 0';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _stockCtrl,
                                enabled: !guardando,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Existencia',
                                  prefixIcon: Icon(Icons.inventory_2_outlined),
                                ),
                                validator: (valor) {
                                  final numero = int.tryParse(
                                    (valor ?? '').trim(),
                                  );
                                  if (numero == null || numero < 0) {
                                    return 'Número entero';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ]),
                      _seccion(Icons.category_outlined, 'Categorías', [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: 4,
                          children: [
                            for (final categoria
                                in Producto.categoriasDisponibles)
                              FilterChip(
                                label: Text(categoria),
                                selected: _categorias.contains(categoria),
                                selectedColor: AppColors.primarioClaro,
                                checkmarkColor: AppColors.primario,
                                onSelected: guardando
                                    ? null
                                    : (seleccionada) => setState(() {
                                        seleccionada
                                            ? _categorias.add(categoria)
                                            : _categorias.remove(categoria);
                                        errorCategorias = null;
                                      }),
                              ),
                          ],
                        ),
                        if (errorCategorias != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              errorCategorias!,
                              style: TextStyle(color: colorError, fontSize: 12),
                            ),
                          ),
                      ]),
                      _seccion(Icons.image_outlined, 'Imagen', [
                        TextFormField(
                          controller: _imagenCtrl,
                          enabled: !guardando,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _actualizarVistaPrevia(),
                          decoration: InputDecoration(
                            labelText: 'URL o ruta de la imagen',
                            helperText:
                                'Ej. https://... o img/productos/coq10.png',
                            helperMaxLines: 2,
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.image_search_outlined),
                              tooltip: 'Actualizar vista previa',
                              onPressed: _actualizarVistaPrevia,
                            ),
                          ),
                        ),
                      ]),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Text(error!, style: TextStyle(color: colorError)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}