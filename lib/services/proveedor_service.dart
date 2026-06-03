import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/proveedor.dart';

class ProveedorService {
  final String _host = "10.0.2.2:8000";

  Future<List<Proveedor>> getProveedores() async {
    try {
      var url = Uri.http(_host, '/provider/providers/');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => Proveedor.fromJson(item)).toList();
      }
    } catch (e) {
      print("Error GET proveedores: $e");
    }
    return [];
  }

  Future<Proveedor?> createProveedor(Proveedor proveedor) async {
    try {
      var url = Uri.http(_host, '/provider/providers/');
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(proveedor.toJson()),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return Proveedor.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      print("Error POST proveedor: $e");
    }
    return null;
  }

  Future<Proveedor?> updateProveedor(int id, Proveedor proveedor) async {
    try {
      var url = Uri.http(_host, '/provider/providers/$id/');
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(proveedor.toJson()),
      );
      if (response.statusCode == 200) {
        return Proveedor.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      print("Error PUT proveedor: $e");
    }
    return null;
  }

  Future<bool> deleteProveedor(int id) async {
    try {
      var url = Uri.http(_host, '/provider/providers/$id/');
      final response = await http.delete(url);
      return response.statusCode == 204 || response.statusCode == 200;
    } catch (e) {
      print("Error DELETE provedor: $e");
    }
    return false;
  }
}