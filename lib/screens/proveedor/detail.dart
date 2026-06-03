import 'package:flutter/material.dart';
import '../../models/proveedor.dart';

class ProveedorDetailScreen extends StatelessWidget {
  final Proveedor proveedor;
  ProveedorDetailScreen({required this.proveedor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ficha del Proveedor")),
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Proveedor: ${proveedor.nombre}", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Divider(),
            SizedBox(height: 10),
            Text("RUC: ${proveedor.ruc}", style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text("Teléfono: ${proveedor.telefono}", style: TextStyle(fontSize: 18)),
            SizedBox(height: 20),
            Row(
              children: [
                Text("Estado actual: ", style: TextStyle(fontSize: 16)),
                Chip(
                  label: Text(proveedor.isPending == 1 ? "PENDIENTE" : "SINCRONIZADO"),
                  backgroundColor: proveedor.isPending == 1 ? Colors.orange.shade100 : Colors.green.shade100,
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}