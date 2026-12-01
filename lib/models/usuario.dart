/// Datos del usuario que la app necesita mostrar.
/// La contraseña NO se guarda aquí: en Firebase la maneja Firebase Auth.
class Usuario {
  final String uid;
  final String nombre;
  final String correo;

  const Usuario({required this.uid, required this.nombre, required this.correo});

  /// Solo el primer nombre, para saludos cortos.
  String get primerNombre {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    return partes.isEmpty || partes.first.isEmpty ? 'Usuario' : partes.first;
  }

  Map<String, dynamic> toMap() => {'nombre': nombre, 'correo': correo};

  factory Usuario.fromMap(String uid, Map<String, dynamic> datos) {
    return Usuario(
      uid: uid,
      nombre: (datos['nombre'] ?? '') as String,
      correo: (datos['correo'] ?? '') as String,
    );
  }
}
