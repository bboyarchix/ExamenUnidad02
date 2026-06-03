import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sales/providers/category_provider.dart';
import 'package:sales/providers/client_provider.dart';
import 'package:sales/providers/product_provider.dart';
import 'package:sales/providers/proveedor_provider.dart';
import 'package:sales/providers/venta_provider.dart';
import 'package:sales/screens/main_screen.dart';

// 1. >>> IMPORTS DE LAS PANTALLAS DE PROVEEDOR INTEGRADOS <<<
import 'package:sales/screens/proveedor/list.dart' as proveedor_list;
import 'package:sales/screens/proveedor/form.dart' as proveedor_form;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => CategoryProvider()),
        ChangeNotifierProvider(create: (context) => ProductProvider()),
        ChangeNotifierProvider(create: (context) => ClientProvider()),
        ChangeNotifierProvider(create: (context) => ProveedorProvider()..loadProveedores()),
        ChangeNotifierProvider(create: (context) => VentaProvider()..loadVentas()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const MainScreen(),

        // 2. >>> RUTAS DEL MATERIALAPP INTEGRADAS <<<
        routes: {
          // Vinculamos la ruta con la clase exacta 'ProveedorListScreen' de tu archivo list.dart
          'proveedor': (context) => proveedor_list.ProveedorListScreen(),

          // Vinculamos la ruta con tu formulario de proveedor
          'proveedor_form': (context) => proveedor_form.ProveedorFormScreen(),
        },
      ),
    );
  }
}