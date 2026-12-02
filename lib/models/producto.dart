class Producto {
  final String id;
  final String nombre;
  final String descripcion;
  final String funcion;
  final String propiedades;
  final double precio;
  final String imagen;
  final List<String> categorias;

  const Producto({
    this.id = '',
    required this.nombre,
    required this.descripcion,
    required this.funcion,
    required this.propiedades,
    required this.precio,
    required this.imagen,
    this.categorias = const [],
  });

  // Los productos iniciales conservan su identidad aunque cambie su nombre.
  String get clave =>
      id.isEmpty ? 'inicial-${Uri.encodeComponent(nombre)}' : id;

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'funcion': funcion,
    'propiedades': propiedades,
    'precio': precio,
    'imagen': imagen,
    'categorias': categorias,
  };

  factory Producto.fromMap(String id, Map<String, dynamic> datos) => Producto(
    id: id,
    nombre: datos['nombre'] as String,
    descripcion: datos['descripcion'] as String,
    funcion: datos['funcion'] as String,
    propiedades: datos['propiedades'] as String,
    precio: (datos['precio'] as num).toDouble(),
    imagen: datos['imagen'] as String,
    categorias: _leerCategorias(datos),
  );

  static List<String> _leerCategorias(Map<String, dynamic> datos) {
    final valor = datos['categorias'] ?? datos['categoria'];
    final categorias = valor is String
        ? [valor]
        : valor is List
        ? List<String>.from(valor)
        : <String>[];
    return categorias
        .map((categoria) {
          final nombre = categoria.trim();
          // Los documentos antiguos guardaban estas categorías sin acentos.
          return switch (nombre.toLowerCase()) {
            'digestion' || 'digestión' => 'Digestión',
            'relajacion' || 'relajación' => 'Relajación',
            'defensas' => 'Defensas',
            'articulaciones' => 'Articulaciones',
            _ => nombre,
          };
        })
        .where((categoria) => categoria.isNotEmpty)
        .toList();
  }
}
