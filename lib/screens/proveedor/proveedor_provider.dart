import 'package:flutter/material.dart';
import 'package:sales/database/database_helper.dart';
import 'package:sales/models/proveedor.dart';
import 'package:sales/services/proveedor_service.dart';

class ProveedorProvider extends ChangeNotifier {
  // 1. Atributos y Servicios Privados
  final ProveedorService _service = ProveedorService();
  List<Proveedor> _proveedores = [];
  bool _isLoading = false;

  // 2. Getters Públicos para la UI (Screens)
  List<Proveedor> get proveedores => _proveedores;
  bool get isLoading => _isLoading;

  // 3. Método: Cargar Proveedores (API REST + Fallback a SQLite Offline-First)
  Future<void> loadProveedores() async {
    _isLoading = true;
    notifyListeners();

    // Intenta consumir los datos en tiempo real desde la API REST
    List<Proveedor> apiList = await _service.getProveedores();

    if (apiList.isNotEmpty) {
      _proveedores = apiList;
    } else {
      // Si la API no responde (Offline), recupera el histórico local desde SQLite
      _proveedores = await DatabaseHelper().getProveedoresLocal();
    }

    _isLoading = false;
    notifyListeners();
  }

  // 4. Método: Guardar Proveedor (Estrategia Online con Fallback Automático a SQLite)
  Future<void> saveProveedor(Proveedor proveedor) async {
    try {
      // Intenta mandar los datos de inmediato a la API REST
      Proveedor? nuevo = await _service.createProveedor(proveedor);

      if (nuevo != null) {
        // Guardado exitoso en el servidor remoto
        _proveedores.add(nuevo);
      } else {
        throw Exception("API retorno nulo");
      }
    } catch (e) {
      print("Guardando en modo Offline");

      // PARTE 2: Forzar el estado local como pendiente (isPending = 1) [cite: 17]
      proveedor.isPending = 1;

      // Inserción persistente dentro de la base de datos local SQLite
      int localId = await DatabaseHelper().insertProveedor(proveedor);
      proveedor.id = localId;

      // Añadirlo temporalmente a la lista en memoria para actualizar la UI
      _proveedores.add(proveedor);
    }

    notifyListeners();
  }

  // 5. Método: Sincronizar Registros Pendientes (Botón Sincronizar de la UI)
  Future<void> sincronizarPendientes() async {
    // Recupera solo los proveedores locales con estado isPending = 1 [cite: 17]
    List<Proveedor> pendientes = await DatabaseHelper().getProveedoresPendientes();

    for (var prov in pendientes) {
      try {
        // Envía el registro pendiente a la API [cite: 18]
        Proveedor? subido = await _service.createProveedor(prov);
        if (subido != null) {
          // Si la API lo procesa con éxito, se elimina de los pendientes de SQLite
          await DatabaseHelper().deleteProveedorLocal(prov.id!);
        }
      } catch (e) {
        print("Error de conexión continuo durante la sincronización: $e");
        break; // Rompe el ciclo si el servidor sigue sin responder
      }
    }

    // Recarga la lista final combinada para actualizar los indicadores visuales [cite: 18, 19]
    await loadProveedores();
  }

  // 6. Método: Eliminar Proveedor
  Future<void> eliminarProveedor(int id) async {
    bool ok = await _service.deleteProveedor(id);
    if (ok) {
      _proveedores.removeWhere((p) => p.id == id);
    } else {
      // Si falla la red, remueve el registro directamente de SQLite
      await DatabaseHelper().deleteProveedorLocal(id);
      _proveedores.removeWhere((p) => p.id == id);
    }
    notifyListeners();
  }
}