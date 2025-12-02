// lib/pages/client/cart_page.dart → VERSIÓN FINAL CON order_items
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/cart_provider.dart';
import '../../services/orders_service.dart';
import '../../models/product.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _checkout(BuildContext context) async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final ordersService = Provider.of<OrdersService>(context, listen: false);

    if (cart.items.isEmpty) return;

    final itemsForOrder = cart.items.map((item) {
      final product = item['product'] as Product;
      final quantity = item['quantity'] as int;
      return {
        'product': product.id,
        'quantity': quantity,
        'price': product.price,
      };
    }).toList();

    try {
      await ordersService.createOrder(cart.total, itemsForOrder);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Compra exitosa! Te avisaremos cuando esté lista'),
          backgroundColor: Colors.green,
        ),
      );

      cart.clear();
      Navigator.pushReplacementNamed(context, '/client/store');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al procesar: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Carrito'), backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
      body: cart.items.isEmpty
          ? const Center(child: Text('Carrito vacío', style: TextStyle(fontSize: 20)))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      final product = item['product'] as Product;
                      final qty = item['quantity'] as int;
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(product.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
                          ),
                          title: Text(product.name),
                          subtitle: Text('Cantidad: $qty'),
                          trailing: Text('\$${product.price * qty}'),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(color: Colors.deepPurple),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL', style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
                          Text('\$${cart.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 60), backgroundColor: Colors.white),
                        onPressed: () => _checkout(context),
                        child: const Text('COMPRAR AHORA', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}