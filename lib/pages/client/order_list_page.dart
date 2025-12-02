// lib/pages/client/order_list.dart → VERSIÓN FINAL CON order_items
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/orders_service.dart';
import '../../utils/pocketbase_extensions.dart';

class OrderListPage extends StatefulWidget {
  const OrderListPage({super.key});
  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  late Future<List<dynamic>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    _ordersFuture = Provider.of<OrdersService>(context, listen: false).getMyOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Órdenes'), backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
      body: FutureBuilder<List<dynamic>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tienes órdenes aún'));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, i) {
              final order = snapshot.data![i];
              final items = order.expand['order_items'] as List<dynamic>? ?? [];

              return Card(
                margin: const EdgeInsets.all(12),
                child: ExpansionTile(
                  leading: CircleAvatar(backgroundColor: Colors.deepPurple, child: Text('${i + 1}')),
                  title: Text('Orden #${order.id.substring(0, 8).toUpperCase()}'),
                  subtitle: Text('${DateFormat('dd/MM/yyyy HH:mm').format(order.getDateTime('created')!)} • ${items.length} productos'),
                  trailing: Text('\$${order.getDouble('total').toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  children: items.map((item) {
                    final product = item.expand['product'].data;
                    return ListTile(
                      leading: const Icon(Icons.inventory_2),
                      title: Text(product['name']),
                      trailing: Text('${item.getInt('quantity')} × \$${item.getDouble('price')}'),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}