import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'routes.dart';
import 'services/pocketbase_service.dart';
import 'services/products_service.dart';
import 'services/orders_service.dart';
import 'services/cart_provider.dart';
import 'services/auth_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        // PocketBase base
        Provider(create: (_) => PocketBaseService()),

        // 🔥 AUTH SERVICE (FALTABA)
        ProxyProvider<PocketBaseService, AuthService>(
          update: (_, pb, __) => AuthService(pb.instance),
        ),

        // Products
        ProxyProvider<PocketBaseService, ProductsService>(
          update: (_, pbService, __) => ProductsService(pbService.instance),
        ),

        // Orders
        ProxyProvider<PocketBaseService, OrdersService>(
          update: (_, pbService, __) => OrdersService(pbService.instance),
        ),

        // Carrito
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Artesanía Store',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: routes,
    );
  }
}
