import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/proveedor_provider.dart';
import 'form.dart';
import 'detail.dart';

class ProveedorListScreen extends StatefulWidget {
  @override
  _ProveedorListScreenState createState() => _ProveedorListScreenState();
}

class _ProveedorListScreenState extends State<ProveedorListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<ProveedorProvider>(context, listen: false).loadProveedores());
  }

  @override
  Widget build(BuildContext context) {
    final provProv = Provider.of<ProveedorProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Módulo Proveedores"),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: "Sincronizar pendientes",
            onPressed: () async {
              await provProv.sincronizarPendientes();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Sincronización completada")),
                );
              }
            },
          )
        ],
      ),
      body: provProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provProv.proveedores.isEmpty
          ? const Center(child: Text("No hay proveedores"))
          : ListView.builder(
        itemCount: provProv.proveedores.length,
        itemBuilder: (context, index) {
          final p = provProv.proveedores[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              title: Text(p.nombre,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("RUC: ${p.ruc} | Tel: ${p.telefono}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chip(
                    label: Text(
                      p.isPending == 1 ? "Pendiente" : "Sincronizado",
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                    backgroundColor:
                    p.isPending == 1 ? Colors.orange : Colors.green,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => provProv.eliminarProveedor(p.id!),
                  ),
                ],
              ),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ProveedorDetailScreen(proveedor: p))),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProveedorFormScreen())
          );
          // Refresca la lista automáticamente en la UI al regresar del formulario
          if (context.mounted) {
            Provider.of<ProveedorProvider>(context, listen: false).loadProveedores();
          }
        },
      ),
    );
  }
}