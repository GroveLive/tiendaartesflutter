// lib/pages/client/store_page.dart → VERSIÓN FINAL INDESTRUCTIBLE + LOGOUT SEGURO

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../services/products_service.dart';
import '../../services/cart_provider.dart';
import '../utils/brush_test_canvas.dart';
import '../../services/auth_service.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  List<Product> products = [];
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final list = await Provider.of<ProductsService>(context, listen: false).getAll();
    setState(() => products = list);
  }

  void _addToCart(Product p) {
    Provider.of<CartProvider>(context, listen: false).add(p);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.name} añadido al carrito'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = selectedCategory == null
        ? products
        : products
            .where((p) => p.categoryName?.toLowerCase().contains(selectedCategory!.toLowerCase()) ?? false)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tienda de Arte'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 8,
        actions: [
          // 🔥 LOGOUT 100% SEGURO (VERSIÓN FINAL)
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              final auth = Provider.of<AuthService>(context, listen: false);

              await auth.logout();

              if (!mounted) return;

              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (_) => false);
                }
              });
            },
          ),

          // 🛒 CARRITO
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                icon: Stack(
                  children: [
                    const Icon(Icons.shopping_cart, size: 28),
                    if (cart.count > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${cart.count}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                onPressed: () => Navigator.pushNamed(context, '/client/cart'),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // FILTROS
          Padding(
            padding: const EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip('Todos', null),
                  _filterChip('Pinceles', 'pincel'),
                  _filterChip('Pinturas', 'pintura'),
                  _filterChip('Lienzos', 'lienzo'),
                ],
              ),
            ),
          ),

          // GRID DE PRODUCTOS
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final p = filtered[i];

                return Card(
                  elevation: 12,
                  shadowColor: Colors.deepPurple.withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // IMAGEN
                      Expanded(
                        flex: 3,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                          child: Image.network(
                            p.imageUrl,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.grey[200],
                                child: const Center(child: CircularProgressIndicator()),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[200],
                              child: const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                            ),
                          ),
                        ),
                      ),

                      // INFO + BOTONES
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: 6),

                            Text(
                              '\$${p.price.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 22,
                                color: Colors.deepPurple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            // COLOR DE PINTURA
                            if (p.type == 'pintura') ...[
                              const SizedBox(height: 10),
                              Center(
                                child: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: p.safeColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 4),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 8,
                                        offset: Offset(0, 4),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 14),

                            // PROBAR PINCEL
                            if (p.type == 'pincel')
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BrushTestCanvas(
                                          strokeWidth: p.safeStrokeWidth,
                                          color: p.safeColor,
                                          productName: p.name,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.brush, size: 22),
                                  label: const Text(
                                    "Probar este pincel",
                                    style: TextStyle(fontSize: 15),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepPurple,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30)),
                                    elevation: 8,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                ),
                              ),

                            // AÑADIR AL CARRITO
                            ElevatedButton(
                              onPressed: p.stock > 0 ? () => _addToCart(p) : null,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 54),
                                backgroundColor:
                                    p.stock > 0 ? Colors.green[700] : Colors.grey[400],
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                elevation: 8,
                              ),
                              child: Text(
                                p.stock > 0 ? 'Añadir al carrito' : 'Sin stock',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String? value) {
    final isSelected = selectedCategory == value;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        selected: isSelected,
        onSelected: (_) => setState(() => selectedCategory = isSelected ? null : value),
        backgroundColor: Colors.grey[200],
        selectedColor: Colors.deepPurple,
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }
}
