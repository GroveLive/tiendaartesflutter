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
   
        Provider(create: (_) => PocketBaseService()),


        ProxyProvider<PocketBaseService, AuthService>(
          update: (_, pb, __) => AuthService(pb.instance),
        ),

        ProxyProvider<PocketBaseService, ProductsService>(
          update: (_, pbService, __) => ProductsService(pbService.instance),
        ),

        
        ProxyProvider<PocketBaseService, OrdersService>(
          update: (_, pbService, __) => OrdersService(pbService.instance),
        ),

        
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
