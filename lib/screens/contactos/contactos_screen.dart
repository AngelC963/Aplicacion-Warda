import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:warda/providers/usuario_provider.dart';
import 'package:warda/widgets/custom_button.dart';
import 'package:warda/widgets/custom_textfield.dart';
import 'package:warda/utils/helpers.dart';
import 'package:warda/models/usuario_model.dart';

class ContactosScreen extends StatefulWidget {
  const ContactosScreen({super.key});

  @override
  State<ContactosScreen> createState() => _ContactosScreenState();
}

class _ContactosScreenState extends State<ContactosScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cargarContactos();
  }

  Future<void> _cargarContactos() async {
    final usuarioProvider = Provider.of<UsuarioProvider>(context, listen: false);
    if (usuarioProvider.usuario != null) {
      await usuarioProvider.cargarUsuario(usuarioProvider.usuario!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final usuarioProvider = Provider.of<UsuarioProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contactos de Emergencia'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogAgregarContacto(context),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: usuarioProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : usuarioProvider.usuario?.contactosEmergencia.isEmpty ?? true
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.contacts_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No tienes contactos de emergencia',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Agrega contactos para estar más seguro',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: 'Agregar contacto',
                        onPressed: () => _mostrarDialogAgregarContacto(context),
                        width: 200,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: usuarioProvider.usuario!.contactosEmergencia.length,
                  itemBuilder: (context, index) {
                    final contacto = usuarioProvider.usuario!.contactosEmergencia[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(contacto.nombre),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(contacto.telefono),
                            Text(
                              contacto.relacion,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () {
                            _confirmarEliminar(context, contacto);
                          },
                        ),
                        onTap: () {
                          // TODO: Llamar al contacto
                          Helpers.showSnackBar(
                            context,
                            'Llamando a ${contacto.nombre}...',
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }

  void _mostrarDialogAgregarContacto(BuildContext context) {
    final nombreController = TextEditingController();
    final telefonoController = TextEditingController();
    final relacionController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Agregar contacto'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'Nombre',
                hint: 'Nombre del contacto',
                controller: nombreController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Teléfono',
                hint: '999 999 999',
                controller: telefonoController,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El teléfono es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Relación',
                hint: 'Ej: Padre, Madre, Hermano',
                controller: relacionController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La relación es requerida';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _isLoading
                ? null
                : () async {
                    if (formKey.currentState!.validate()) {
                      setState(() => _isLoading = true);
                      final usuarioProvider = Provider.of<UsuarioProvider>(
                        context,
                        listen: false,
                      );
                      final success = await usuarioProvider.agregarContactoEmergencia(
                        usuarioProvider.usuario!.id,
                        nombreController.text.trim(),
                        telefonoController.text.trim(),
                        relacionController.text.trim(),
                      );
                      setState(() => _isLoading = false);
                      Navigator.pop(context);
                      if (success) {
                        Helpers.showSnackBar(
                          context,
                          'Contacto agregado exitosamente',
                          color: Colors.green,
                        );
                      }
                    }
                  },
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, ContactoEmergencia contacto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar contacto'),
        content: Text(
          '¿Estás seguro de eliminar a ${contacto.nombre}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implementar eliminar contacto
              Helpers.showSnackBar(
                context,
                'Contacto eliminado',
                color: Colors.green,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}