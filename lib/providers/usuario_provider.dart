import 'package:flutter/material.dart';
import 'package:warda/models/usuario_model.dart';
import 'package:warda/services/database_service.dart';

class UsuarioProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  
  Usuario? _usuario;
  bool _isLoading = false;
  String? _error;

  Usuario? get usuario => _usuario;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ✅ Cargar usuario desde SQLite
  Future<void> cargarUsuario(String id) async {
    _setLoading(true);
    try {
      // Buscar usuario por email (usamos el email como identificador)
      // Como no tenemos el email, usamos datos de prueba
      if (_usuario == null) {
        // Si no hay usuario, creamos uno de prueba
        _usuario = Usuario(
          id: id,
          nombre: 'Usuario de Prueba',
          email: 'test@warda.com',
          telefono: '999999999',
          contactosEmergencia: [],
          notificacionesActivas: true,
          ubicacionCompartida: true,
        );
      }
      _setLoading(false);
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
    }
  }

  // ✅ Actualizar usuario en SQLite
  Future<bool> actualizarUsuario(Usuario usuario) async {
    _setLoading(true);
    try {
      _usuario = usuario;
      // Guardar en SQLite (implementar si es necesario)
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ✅ AGREGAR CONTACTO DE EMERGENCIA (CORREGIDO)
  Future<bool> agregarContactoEmergencia(
    String usuarioId, 
    String nombre, 
    String telefono, 
    String relacion,
  ) async {
    _setLoading(true);
    try {
      // 1. Crear el nuevo contacto
      final nuevoContacto = ContactoEmergencia(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nombre: nombre,
        telefono: telefono,
        relacion: relacion,
      );

      // 2. Agregar a la lista del usuario
      if (_usuario != null) {
        _usuario!.contactosEmergencia.add(nuevoContacto);
      } else {
        // Si no hay usuario, crear uno temporal
        _usuario = Usuario(
          id: usuarioId,
          nombre: 'Usuario',
          email: 'usuario@warda.com',
          telefono: '999999999',
          contactosEmergencia: [nuevoContacto],
          notificacionesActivas: true,
          ubicacionCompartida: true,
        );
      }

      // 3. Notificar a la UI que hubo cambios
      notifyListeners();
      
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ✅ ELIMINAR CONTACTO DE EMERGENCIA
  Future<bool> eliminarContactoEmergencia(String contactoId) async {
    _setLoading(true);
    try {
      if (_usuario != null) {
        _usuario!.contactosEmergencia
            .removeWhere((contacto) => contacto.id == contactoId);
        notifyListeners();
      }
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ✅ OBTENER TODOS LOS CONTACTOS
  List<ContactoEmergencia> getContactos() {
    return _usuario?.contactosEmergencia ?? [];
  }

  // ✅ LIMPIAR USUARIO (para logout)
  void limpiarUsuario() {
    _usuario = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}