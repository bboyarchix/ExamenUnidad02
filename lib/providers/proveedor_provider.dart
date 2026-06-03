import 'package:flutter/material.dart';
import '../models/proveedor.dart';
import '../services/proveedor_service.dart';
import '../database/database_helper.dart';

class ProveedorProvider extends ChangeNotifier {
  final ProveedorService _service = ProveedorService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Proveedor> _proveedores = [];
  List<Proveedor> get proveedores => _proveedores;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadProveedores() async {
    _isLoading = true;
    notifyListeners();

    List<Proveedor> apiList = await _service.getProveedores();
    List<Proveedor> pendientes = await _dbHelper.getProveedoresPendientes();
    _proveedores = [...apiList, ...pendientes];

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveProveedor(Proveedor proveedor) async {
    try {
      Proveedor? nuevo = await _service.createProveedor(proveedor);
      if (nuevo != null) {
        _proveedores.insert(0, nuevo);
      } else {
        throw Exception("Sin conexión");
      }
    } catch (e) {
      proveedor.isPending = 1;
      int localId = await _dbHelper.insertProveedor(proveedor);
      proveedor.id = localId;
      _proveedores.insert(0, proveedor);
    }
    notifyListeners();
  }

  Future<void> sincronizarPendientes() async {
    List<Proveedor> pendientes = await _dbHelper.getProveedoresPendientes();
    for (var prov in pendientes) {
      try {
        Proveedor? subido = await _service.createProveedor(prov);
        if (subido != null) {
          await _dbHelper.deleteProveedorLocal(prov.id!);
          int idx = _proveedores.indexWhere((p) => p.id == prov.id);
          if (idx != -1) _proveedores[idx] = subido;
        }
      } catch (e) {
        break;
      }
    }
    notifyListeners();
  }

  Future<void> updateProveedor(int id, Proveedor proveedor) async {
    try {
      Proveedor? actualizado = await _service.updateProveedor(id, proveedor);
      if (actualizado != null) {
        int idx = _proveedores.indexWhere((p) => p.id == id);
        if (idx != -1) _proveedores[idx] = actualizado;
        notifyListeners();
      }
    } catch (e) {
      print("Error al editar: $e");
    }
  }

  Future<void> eliminarProveedor(int id) async {
    bool ok = await _service.deleteProveedor(id);
    if (ok) {
      _proveedores.removeWhere((p) => p.id == id);
    } else {
      await _dbHelper.deleteProveedorLocal(id);
      _proveedores.removeWhere((p) => p.id == id);
    }
    notifyListeners();
  }
}