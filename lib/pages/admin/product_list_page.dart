import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../services/products_service.dart';
import '../../services/auth_service.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});
  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _productsFuture =
        Provider.of<ProductsService>(context, listen: false).getAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Productos'),
        leading: IconButton(
          icon: const Icon(Icons.dashboard),
          onPressed: () => Navigator.pushNamed(context, '/admin/dashboard'),
        ),

        /// 🔥 BOTÓN DE LOGOUT
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final auth =
                  Provider.of<AuthService>(context, listen: false);

              await auth.logout();

              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.pushNamed(context, '/admin/product-form'),
      ),

      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay productos aún'));
          }

          final products = snapshot.data!;
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              return Card(
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      p.imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(p.name),
                  subtitle:
                      Text('${p.type} • \$${p.price} • Stock: ${p.stock}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await Provider.of<ProductsService>(context,
                              listen: false)
                          .deleteProduct(p.id);
                      setState(() => _load());
                    },
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/admin/product-form',
                    arguments: p,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
