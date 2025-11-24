import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:provider/provider.dart';
import '../../services/pocketbase_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int totalProducts = 0;
  int totalOrders = 0;
  int lowStock = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final pb = Provider.of<PocketBaseService>(context, listen: false).instance;
    final products = await pb.collection('products').getFullList();
    final orders = await pb.collection('orders').getFullList();
    setState(() {
      totalProducts = products.length;
      totalOrders = orders.length;
      lowStock = products.where((p) => p.getIntValue('stock') < 10).length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Admin')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          children: [
            _buildStatCard('Productos Totales', totalProducts, Icons.inventory_2, Colors.blue),
            _buildStatCard('Órdenes Totales', totalOrders, Icons.shopping_cart, Colors.green),
            _buildStatCard('Stock Bajo (<10)', lowStock, Icons.warning, Colors.red),
            _buildStatCard('Gestión Productos', 0, Icons.edit, Colors.purple,
                onTap: () => Navigator.pushNamed(context, '/admin/products')),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, int value, IconData icon, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 6,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Text('$value', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}