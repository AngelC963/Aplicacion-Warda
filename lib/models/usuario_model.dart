class Usuario {
  final String id;
  final String nombre;
  final String email;
  final String telefono;
  final String? fotoUrl;
  final List<ContactoEmergencia> contactosEmergencia;
  final bool notificacionesActivas;
  final bool ubicacionCompartida;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.telefono,
    this.fotoUrl,
    this.contactosEmergencia = const [],
    this.notificacionesActivas = true,
    this.ubicacionCompartida = true,
  });

  // Convertir a Map para guardar en base de datos
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'fotoUrl': fotoUrl,
      'contactosEmergencia': contactosEmergencia.map((c) => c.toMap()).toList(),
      'notificacionesActivas': notificacionesActivas,
      'ubicacionCompartida': ubicacionCompartida,
    };
  }

  // Crear desde Map
  factory Usuario.fromMap(Map<String, dynamic> map) {
    return Usuario(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      email: map['email'] ?? '',
      telefono: map['telefono'] ?? '',
      fotoUrl: map['fotoUrl'],
      contactosEmergencia: map['contactosEmergencia'] != null
          ? List<ContactoEmergencia>.from(
              map['contactosEmergencia'].map((c) => ContactoEmergencia.fromMap(c)))
          : [],
      notificacionesActivas: map['notificacionesActivas'] ?? true,
      ubicacionCompartida: map['ubicacionCompartida'] ?? true,
    );
  }
}

class ContactoEmergencia {
  final String id;
  final String nombre;
  final String telefono;
  final String relacion;

  ContactoEmergencia({
    required this.id,
    required this.nombre,
    required this.telefono,
    required this.relacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'relacion': relacion,
    };
  }

  factory ContactoEmergencia.fromMap(Map<String, dynamic> map) {
    return ContactoEmergencia(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      telefono: map['telefono'] ?? '',
      relacion: map['relacion'] ?? '',
    );
  }
}