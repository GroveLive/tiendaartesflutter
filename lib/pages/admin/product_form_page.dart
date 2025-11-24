import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:http/http.dart' as http;
import '../../models/product.dart';
import '../../models/category.dart';
import '../../services/products_service.dart';
import '../../services/pocketbase_service.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key});
  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _sizeCtrl = TextEditingController();

  String? _selectedCategory;
  String _selectedType = 'pintura';
  Color _selectedColor = Colors.blue;
  String? _colorHex;
  XFile? _imageFile;
  List<Category> _categories = [];
  String? _editingId;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final product = ModalRoute.of(context)?.settings.arguments as Product?;
    if (product != null && _editingId == null) {
      _editingId = product.id;
      _nameCtrl.text = product.name;
      _priceCtrl.text = product.price.toString();
      _stockCtrl.text = product.stock.toString();
      _selectedType = product.type;
      _selectedCategory = product.categoryName;
      _sizeCtrl.text = product.size ?? '';
      if (product.colorHex != null) {
        _colorHex = product.colorHex;
        _selectedColor = Color(int.parse('0xFF${product.colorHex!.replaceFirst('#', '')}'));
      }
    }
  }

  Future<void> _loadCategories() async {
    final cats = await Provider.of<ProductsService>(context, listen: false).getCategories();
    setState(() => _categories = cats);
    if (_categories.isNotEmpty && _selectedCategory == null) {
      _selectedCategory = _categories.first.id;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = picked);
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Elige color'),
        content: BlockPicker(
          pickerColor: _selectedColor,
          onColorChanged: (c) {
            setState(() {
              _selectedColor = c;
              _colorHex = '#${c.value.toRadixString(16).substring(2, 8).toUpperCase()}';
            });
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      "name": _nameCtrl.text,
      "price": double.parse(_priceCtrl.text),
      "stock": int.parse(_stockCtrl.text),
      "category": _selectedCategory ?? "",
      "type": _selectedType,
      "created_by": Provider.of<PocketBaseService>(context, listen: false).instance.authStore.model!.id,
      "colorHex": _selectedType == 'pintura' ? _colorHex : "",
      "size": _selectedType == 'lienzo' ? _sizeCtrl.text : "",
    };

    try {
      if (_editingId == null) {
        await Provider.of<ProductsService>(context, listen: false).createProduct(data, _imageFile);
      } else {
        await Provider.of<ProductsService>(context, listen: false).updateProduct(_editingId!, data, _imageFile);
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editingId == null ? 'Nuevo Producto' : 'Editar Producto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nombre'), validator: (v) => v!.isEmpty ? 'Requerido' : null),
              TextFormField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Requerido' : null),
              TextFormField(controller: _stockCtrl, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Requerido' : null),
              DropdownButtonFormField<String>(
                value: _selectedType,
                items: ['pintura', 'pincel', 'lienzo'].map((e) => DropdownMenuItem(value: e, child: Text(e.capitalize()))).toList(),
                onChanged: (v) => setState(() => _selectedType = v!),
                decoration: const InputDecoration(labelText: 'Tipo'),
              ),
              if (_categories.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: _categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v),
                  decoration: const InputDecoration(labelText: 'Categoría'),
                ),
              if (_selectedType == 'pintura') ...[
                ElevatedButton(onPressed: _showColorPicker, child: const Text('Seleccionar color')),
                if (_colorHex != null) Text('Color: $_colorHex'),
              ],
              if (_selectedType == 'lienzo')
                TextFormField(controller: _sizeCtrl, decoration: const InputDecoration(labelText: 'Tamaño (ej: 50x70 cm)')),
              const SizedBox(height: 20),
              _imageFile == null ? const Text('Sin imagen') : Image.file(File(_imageFile!.path), height: 200),
              ElevatedButton(onPressed: _pickImage, child: const Text('Seleccionar imagen')),
              const SizedBox(height: 30),
              ElevatedButton(onPressed: _save, child: const Text('Guardar')),
            ],
          ),
        ),
      ),
    );
  }
}

extension on String {
  String capitalize() => '${this[0].toUpperCase()}${substring(1)}';
}