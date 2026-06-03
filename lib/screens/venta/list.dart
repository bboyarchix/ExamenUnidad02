import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/venta.dart';
import '../../providers/venta_provider.dart';


class VentaFormScreen extends StatefulWidget {
  @override
  _VentaFormScreenState createState() => _VentaFormScreenState();
}

class _VentaFormScreenState extends State<VentaFormScreen> {
  int? _clienteSeleccionado;
  int? _productoSeleccionado;
  final _totalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Provider.of<VentaProvider>(context, listen: false).loadCatalogos();
  }

  @override
  Widget build(BuildContext context) {
    final vProv = Provider.of<VentaProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Registrar Operación"),
        backgroundColor: Colors.orange, // 👈 Integrado para mantener tu estilo visual naranja
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              hint: const Text("Seleccionar Cliente"),
              value: _clienteSeleccionado,
              items: vProv.clientes.map<DropdownMenuItem<int>>((c) {
                return DropdownMenuItem<int>(value: c['id'], child: Text(c['nombre']));
              }).toList(),
              onChanged: (val) => setState(() => _clienteSeleccionado = val),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<int>(
              hint: const Text("Seleccionar Producto"),
              value: _productoSeleccionado,
              items: vProv.productos.map<DropdownMenuItem<int>>((p) {
                return DropdownMenuItem<int>(value: p['id'], child: Text(p['nombre']));
              }).toList(),
              onChanged: (val) => setState(() => _productoSeleccionado = val),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _totalController,
              decoration: const InputDecoration(labelText: "Importe Total (S/.)"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 35),
            ElevatedButton(
              onPressed: () async {
                if (_clienteSeleccionado != null && _productoSeleccionado != null && _totalController.text.isNotEmpty) {
                  final v = Venta(
                    fecha: DateTime.now().toString().substring(0, 10),
                    total: double.parse(_totalController.text),
                    clienteId: _clienteSeleccionado!,
                    productoId: _productoSeleccionado!,
                  );
                  await vProv.saveVenta(v);
                  Navigator.pop(context);
                }
              },
              child: const Text("Completar Transacción"),
            )
          ],
        ),
      ),
    );
  }
}