import 'package:flutter/material.dart';

import '../theme.dart';

class ProductoImagen extends StatelessWidget {
  const ProductoImagen(this.ruta, {super.key});
  final String ruta;

  @override
  Widget build(BuildContext context) {
    Widget error(BuildContext context, Object error, StackTrace? stack) =>
        const Icon(
          Icons.inventory_2_outlined,
          size: 65,
          color: AppColors.primario,
        );
    if (ruta.isEmpty) return error(context, '', null);
    return ruta.startsWith('https://') || ruta.startsWith('http://')
        ? Image.network(ruta, fit: BoxFit.contain, errorBuilder: error)
        : Image.asset(ruta, fit: BoxFit.contain, errorBuilder: error);
  }
}
