/// Datos del usuario que la app necesita mostrar.
/// La contraseña NO se guarda aquí: en Firebase la maneja Firebase Auth.
class Usuario {
  final String uid;
  final String nombre;
  final String correo;
  final bool esAdministrador;

  const Usuario({
    required this.uid,
    required this.nombre,
    required this.correo,
    this.esAdministrador = false,
  });

  /// Solo el primer nombre, para saludos cortos.
  String get primerNombre {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    return partes.isEmpty || partes.first.isEmpty ? 'Usuario' : partes.first;
  }

  Map<String, dynamic> toMap() => {'nombre': nombre, 'correo': correo};

  factory Usuario.fromMap(
    String uid,
    Map<String, dynamic> datos, {
    bool esAdministrador = false,
  }) {
    return Usuario(
      uid: uid,
      esAdministrador: esAdministrador,
      nombre: (datos['nombre'] ?? '') as String,
      correo: (datos['correo'] ?? '') as String,
    );
  }
}
