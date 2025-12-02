// lib/pages/admin/orders_page.dart → FUNCIONA 100% SIN IMPORTAR NADA EXTRA
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../services/pocketbase_service.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});
  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  List<dynamic> orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => isLoading = true);
    try {
      final pb = Provider.of<PocketBaseService>(context, listen: false).instance;
      final records = await pb.collection('orders').getFullList();

      // Ordenamos por created (directo del data)
      records.sort((a, b) {
        final dateA = DateTime.tryParse(a.data['created'] ?? '');
        final dateB = DateTime.tryParse(b.data['created'] ?? '');
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        return dateB.compareTo(dateA);
      });

      setState(() {
        orders = records;
        isLoading = false;
      });
    } catch (e) {
      print("ERROR: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateStatus(String id, String status) async {
    final pb = Provider.of<PocketBaseService>(context, listen: false).instance;
    await pb.collection('orders').update(id, body: {'status': status});
    _loadOrders();
  }

  Color _getColor(String status) => switch (status.toLowerCase()) {
        'pendiente' => Colors.orange,
        'enviado' => Colors.blue,
        'entregado' => Colors.green,
        'cancelado' => Colors.red,
        _ => Colors.grey,
      };

  String _capitalize(String s) => s.isEmpty ? '' : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Órdenes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadOrders)],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepPurple))
          : orders.isEmpty
              ? const Center(child: Text('No hay órdenes aún', style: TextStyle(fontSize: 20)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (_, i) {
                    final o = orders[i];
                    final data = o.data; // ← Acceso directo al mapa
                    final status = (data['status'] as String?) ?? 'pendiente';
                    final total = (data['total'] as num?)?.toDouble() ?? 0.0;
                    final createdStr = data['created'] as String?;
                    final fecha = createdStr != null ? DateTime.parse(createdStr) : DateTime.now();

                    return Card(
                      elevation: 8,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepPurple,
                          child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        title: Text('Orden #${o.id.substring(0, 8).toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(fecha)),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('\$${total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                            const SizedBox(height: 8),
                            PopupMenuButton<String>(
                              onSelected: (v) => _updateStatus(o.id, v),
                              itemBuilder: (_) => ['pendiente','enviado','entregado','cancelado']
                                  .map((s) => PopupMenuItem(value: s, child: Text(_capitalize(s))))
                                  .toList(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(color: _getColor(status).withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                                child: Text(status.toUpperCase(), style: TextStyle(color: _getColor(status), fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}