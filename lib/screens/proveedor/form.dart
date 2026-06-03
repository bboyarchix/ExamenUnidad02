import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales/models/proveedor.dart';
import 'package:sales/providers/proveedor_provider.dart';

class ProveedorFormScreen extends StatefulWidget {
  @override
  _ProveedorFormScreenState createState() => _ProveedorFormScreenState();
}

class _ProveedorFormScreenState extends State<ProveedorFormScreen> {
  // Llave global para validar los campos del formulario
  final _formKey = GlobalKey<FormState>();

  // Controladores para capturar el texto de cada input
  final _nombreCtrl = TextEditingController();
  final _rucCtrl = TextEditingController();
  final _telCtrl = TextEditingController();

  @override
  void dispose() {
    // Limpieza de controladores al cerrar la pantalla para evitar fugas de memoria
    _nombreCtrl.dispose();
    _rucCtrl.dispose();
    _telCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nuevo Proveedor"),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, // Vinculación de la llave del formulario
          child: Column(
            children: [
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre Comercial'),
                validator: (value) => (value == null || value.isEmpty) ? 'Por favor ingrese el nombre' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _rucCtrl,
                decoration: const InputDecoration(labelText: 'Número de RUC'),
                keyboardType: TextInputType.number,
                validator: (value) => (value == null || value.isEmpty) ? 'Por favor ingrese el RUC' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _telCtrl,
                decoration: const InputDecoration(labelText: 'Teléfono de Contacto'),
                keyboardType: TextInputType.phone,
                validator: (value) => (value == null || value.isEmpty) ? 'Por favor ingrese el teléfono' : null,
              ),
              const SizedBox(height: 35),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF3EFFF), // Color claro similar a tu captura
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () async {
                  // 1. Valida que las reglas de los inputs se cumplan
                  if (_formKey.currentState!.validate()) {
                    try {
                      // 2. Crea el objeto con los datos ingresados
                      final nuevoProveedor = Proveedor(
                        nombre: _nombreCtrl.text,
                        ruc: _rucCtrl.text,
                        telefono: _telCtrl.text,
                      );

                      // 3. Envía los datos al Provider de forma asíncrona
                      await Provider.of<ProveedorProvider>(context, listen: false)
                          .saveProveedor(nuevoProveedor);

                      // 4. Si todo sale bien, cierra el formulario y regresa a la lista
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    } catch (e) {
                      // Si ocurre un error inesperado, te lo muestra en una barra inferior
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Error al guardar: $e"), backgroundColor: Colors.red),
                        );
                      }
                    }
                  }
                },
                child: const Text(
                  "Registrar",
                  style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}