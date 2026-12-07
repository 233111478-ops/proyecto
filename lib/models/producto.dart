class Producto {
  /// Categorías que maneja el negocio (home, catálogo y formulario).
  static const List<String> categoriasDisponibles = [
    'Digestión',
    'Relajación',
    'Defensas',
    'Articulaciones',
  ];

  final String id;
  final String nombre;
  final String descripcion;
  final String funcion;
  final String propiedades;
  final double precio;
  final String imagen;
  final List<String> categorias;
  final int stock;

  const Producto({
    this.id = '',
    required this.nombre,
    required this.descripcion,
    required this.funcion,
    required this.propiedades,
    required this.precio,
    required this.imagen,
    this.categorias = const [],
    this.stock = 0,
  });

  bool get disponible => stock > 0;
  String get precioTexto => '\$${precio.toStringAsFixed(2)} MXN';

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'funcion': funcion,
    'propiedades': propiedades,
    'precio': precio,
    'imagen': imagen,
    'categorias': categorias,
    'stock': stock,
  };

  /// Con valores por defecto: un documento incompleto no tumba el catálogo.
  factory Producto.fromMap(String id, Map<String, dynamic> datos) => Producto(
    id: id,
    nombre: datos['nombre'] as String? ?? 'Sin nombre',
    descripcion: datos['descripcion'] as String? ?? '',
    funcion: datos['funcion'] as String? ?? '',
    propiedades: datos['propiedades'] as String? ?? '',
    precio: (datos['precio'] as num?)?.toDouble() ?? 0,
    imagen: datos['imagen'] as String? ?? '',
    categorias: _leerCategorias(datos),
    stock: (datos['stock'] as num?)?.toInt() ?? 0,
  );

  static List<String> _leerCategorias(Map<String, dynamic> datos) {
    final valor = datos['categorias'] ?? datos['categoria'];
    final categorias = valor is String
        ? [valor]
        : valor is List
        ? valor.map((c) => '$c').toList()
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