import 'package:cloud_firestore/cloud_firestore.dart';

/// Perfil del cliente guardado en la colección `usuarios/{uid}`.
class Usuario {
  final String uid;
  final String nombre;
  final String correo;
  final String telefono;

  const Usuario({
    required this.uid,
    required this.nombre,
    required this.correo,
    this.telefono = '',
  });

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'correo': correo,
    'telefono': telefono,
    'creadoEn': FieldValue.serverTimestamp(),
  };

  factory Usuario.fromMap(String uid, Map<String, dynamic> datos) => Usuario(
    uid: uid,
    nombre: datos['nombre'] as String? ?? '',
    correo: datos['correo'] as String? ?? '',
    telefono: datos['telefono'] as String? ?? '',
  );
}