// lib/pages/client/cart_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/cart_provider.dart';
import '../../services/orders_service.dart';
import '../../models/product.dart';
import '../../services/pocketbase_service.dart';


class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _checkout(BuildContext context) async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final ordersService = Provider.of<OrdersService>(context, listen: false);

    if (cart.items.isEmpty) return;

    final itemsForOrder = cart.items.map((item) {
      final product = item['product'] as Product;
      final quantity = item['quantity'] as int;
      final price = product.price;

      // FORZAMOS que sean números válidos
      return {
        'product': product.id,
        'quantity': quantity,
        'price': price is double ? price : double.parse(price.toString()),
      };
    }).toList();

    try {
      await ordersService.createOrder(cart.total, itemsForOrder);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Compra realizada con éxito!'),
          backgroundColor: Colors.green,
        ),
      );

      cart.clear();
      Navigator.pushReplacementNamed(context, '/client/store');
    } catch (e) {
      print("ERROR FINAL: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Carrito')),
      body: cart.items.isEmpty
          ? const Center(child: Text('El carrito está vacío'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, i) {
                      final item = cart.items[i];
                      final product = item['product'] as Product;
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            product.imageUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 60),
                          ),
                        ),
                        title: Text(product.name),
                        subtitle: Text('Cantidad: ${item['quantity']} × \$${product.price}'),
                        trailing: Text('\$${(product.price * (item['quantity'] as num)).toStringAsFixed(2)}'),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.grey[200],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total:', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      Text('\$${cart.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      backgroundColor: Colors.deepPurple,
                    ),
                    onPressed: () => _checkout(context),
                    child: const Text('PAGAR AHORA', style: TextStyle(fontSize: 18, color: Colors.white)),
                  ),
                ),
              ],
            ),
    );
  }
}