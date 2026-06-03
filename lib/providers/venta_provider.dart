import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/venta.dart';

class VentaProvider extends ChangeNotifier {
  final String _host = "10.0.2.2:8000";

  List<Venta> _ventas = [];
  List<dynamic> _clientes = [];
  List<dynamic> _productos = [];

  List<Venta> get ventas => _ventas;
  List<dynamic> get clientes => _clientes;
  List<dynamic> get productos => _productos;

  Future<void> loadCatalogos() async {
    try {
      final resCli  = await http.get(Uri.http(_host, '/client/clients/'));
      final resProd = await http.get(Uri.http(_host, '/product/products/'));
      if (resCli.statusCode == 200)  _clientes  = jsonDecode(resCli.body);
      if (resProd.statusCode == 200) _productos = jsonDecode(resProd.body);
      notifyListeners();
    } catch (e) {
      print("Error catálogos: $e");
    }
  }

  Future<void> loadVentas() async {
    try {
      final response = await http.get(Uri.http(_host, '/sale/sales/'));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        _ventas = body.map((item) => Venta.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      print("Error cargando ventas: $e");
    }
  }

  Future<void> saveVenta(Venta venta) async {
    try {
      // La API espera este formato exacto:
      final body = {
        "client": venta.clienteId,
        "details": [
          {"product": venta.productoId, "quantity": 1}
        ]
      };
      final response = await http.post(
        Uri.http(_host, '/sale/sales/'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        await loadVentas();
      } else {
        print("Error venta: ${response.statusCode} — ${response.body}");
      }
    } catch (e) {
      print("Error guardando venta: $e");
    }
  }
}