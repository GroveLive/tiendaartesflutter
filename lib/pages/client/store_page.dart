// lib/pages/client/store_page.dart → VERSIÓN DEFINITIVA 100% FUNCIONAL 2025
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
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
  List<Product> allProducts = [];
  List<Product> filteredProducts = [];
  String selectedType = 'todos';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() => _filterProducts();

  Future<void> _loadProducts() async {
    final list = await Provider.of<ProductsService>(context, listen: false).getAll();
    setState(() {
      allProducts = list;
      filteredProducts = list;
    });
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      filteredProducts = allProducts.where((p) {
        final matchesType = selectedType == 'todos' || p.type == selectedType;
        final matchesSearch = query.isEmpty || p.name.toLowerCase().contains(query);
        return matchesType && matchesSearch;
      }).toList();
    });
  }

  void _filterByType(String type) {
    setState(() {
      selectedType = type;
      _filterProducts();
    });
  }

  void _addToCart(Product p) {
    Provider.of<CartProvider>(context, listen: false).add(p);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Text('${p.name} añadido al carrito', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.green[700],
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // VERSIÓN 100% CORRECTA: FUNCIONA CON flex_color_picker 3.3+
  void _openCustomColorPicker(Product originalProduct) async {
    final Color? selectedColor = await showColorPickerDialog(
      context,
      originalProduct.displayColor, // Color inicial
      title: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          '¡Elige tu color personalizado!',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.deepPurple),
        ),
      ),
      width: 44,
      height: 44,
      spacing: 10,
      runSpacing: 10,
      borderRadius: 20,
      wheelDiameter: 320,
      wheelWidth: 20,
      showColorCode: true,
      colorCodeHasColor: true,
      showRecentColors: true,
      pickersEnabled: const {
        ColorPickerType.wheel: true,
        ColorPickerType.primary: true,
        ColorPickerType.accent: true,
      },
      actionButtons: const ColorPickerActionButtons(
        okButton: true,
        closeButton: true,
        dialogActionButtons: true,
      ),
      constraints: const BoxConstraints(maxWidth: 420, minHeight: 540),
    );

    // Si el usuario presionó "OK" → selectedColor no es null
    if (selectedColor != null && mounted) {
      final hex = '#${selectedColor.value.toRadixString(16).substring(2, 8).toUpperCase()}';

      final customProduct = originalProduct.copyWith(
        name: '${originalProduct.name} - $hex',
        price: originalProduct.price + 20000,
        color: hex,
      );

      _addToCart(customProduct);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selectedColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, 4))],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text('¡$hex añadido al carrito!', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white))),
            ],
          ),
          backgroundColor: selectedColor.withOpacity(0.95),
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          margin: const EdgeInsets.all(20),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Arte & Colores', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, __) => Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart, size: 30),
                  onPressed: () => Navigator.pushNamed(context, '/client/cart'),
                ),
                if (cart.count > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: Text('${cart.count}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, size: 28),
            onPressed: () async {
              await Provider.of<AuthService>(context, listen: false).logout();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            decoration: const BoxDecoration(color: Colors.deepPurple, borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                hintStyle: TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                filled: true,
                fillColor: Colors.white.withOpacity(0.2),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _categoryChip('Todos', 'todos'), const SizedBox(width: 10),
                  _categoryChip('Lienzos', 'lienzo'), const SizedBox(width: 10),
                  _categoryChip('Pinturas', 'pintura'), const SizedBox(width: 10),
                  _categoryChip('Pinceles', 'pincel'),
                ],
              ),
            ),
          ),

          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sentiment_dissatisfied, size: 100, color: Colors.grey),
                        SizedBox(height: 20),
                        Text('No se encontraron productos', style: TextStyle(fontSize: 20)),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.64,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (_, i) {
                      final p = filteredProducts[i];

                      return Hero(
                        tag: 'product_${p.id}',
                        child: Card(
                          elevation: 15,
                          shadowColor: Colors.deepPurple.withOpacity(0.3),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          child: Column(
                            children: [
                              Expanded(
                                flex: 3,
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                  child: Image.network(
                                    p.imageUrl,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    loadingBuilder: (_, child, progress) => progress == null ? child : Container(color: Colors.grey[200], child: const Center(child: CircularProgressIndicator())),
                                    errorBuilder: (_, __, ___) => Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, size: 80)),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17), maxLines: 2, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 6),
                                    Text('\$${p.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 24, color: Colors.deepPurple, fontWeight: FontWeight.bold)),

                                    if (p.type == 'pintura') ...[
                                      const SizedBox(height: 12),
                                      Center(
                                        child: GestureDetector(
                                          onTap: p.isColorCustomizable ? () => _openCustomColorPicker(p) : null,
                                          child: Container(
                                            width: 70,
                                            height: 70,
                                            decoration: BoxDecoration(
                                              color: p.displayColor,
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.white, width: 5),
                                              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 6))],
                                              gradient: p.color == 'custom'
                                                  ? const LinearGradient(colors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple])
                                                  : null,
                                            ),
                                            child: p.isColorCustomizable ? const Icon(Icons.palette, color: Colors.white, size: 36) : null,
                                          ),
                                        ),
                                      ),
                                      if (p.isColorCustomizable)
                                        const Padding(
                                          padding: EdgeInsets.only(top: 8),
                                          child: Text("Toca para personalizar", style: TextStyle(fontSize: 13, color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                                        ),
                                    ],

                                    const SizedBox(height: 16),

                                    if (p.type == 'pincel')
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BrushTestCanvas(strokeWidth: p.safeStrokeWidth, color: p.safeColor, productName: p.name))),
                                          icon: const Icon(Icons.brush, size: 20),
                                          label: const Text("Probar pincel"),
                                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple[600], foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 8),
                                        ),
                                      ),

                                    const SizedBox(height: 8),

                                    SizedBox(
                                      width: double.infinity,
                                      height: 50,
                                      child: ElevatedButton(
                                        onPressed: p.stock > 0
                                            ? () => p.isColorCustomizable
                                                ? _openCustomColorPicker(p)
                                                : _addToCart(p)
                                            : null,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: p.stock > 0 ? Colors.green[700] : Colors.grey[400],
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                          elevation: p.stock > 0 ? 12 : 0,
                                        ),
                                        child: Text(p.stock > 0 ? (p.isColorCustomizable ? 'Personalizar color' : 'Añadir al carrito') : 'Sin stock', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(String title, String value) {
    final isSelected = selectedType == value;
    return GestureDetector(
      onTap: () => _filterByType(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurple : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? Colors.deepPurple : Colors.grey[300]!, width: 2),
          boxShadow: isSelected ? [BoxShadow(color: Colors.deepPurple.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))] : null,
        ),
        child: Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}