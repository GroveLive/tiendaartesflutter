// lib/pages/admin/product_form_page.dart → VERSIÓN DIOS: PINTURA PERSONALIZABLE + TODO FUNCIONA
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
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
  final _strokeWidthCtrl = TextEditingController();

  String? _selectedCategory;
  String _selectedType = 'pintura';
  
  // COLOR Y MODO PERSONALIZABLE
  Color _selectedColor = Colors.deepPurple;
  String? _colorHex; // será #FF0066 o "custom" o "custom:#FF0066"
  bool _allowCustomColor = false; // si el cliente puede elegir
  String? _defaultCustomColor; // color sugerido si es custom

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
      _selectedCategory = product.categoryId;
      _sizeCtrl.text = product.size ?? '';
      if (product.strokeWidth != null) {
        _strokeWidthCtrl.text = product.strokeWidth!.toStringAsFixed(1);
      }

      // CARGAR COLOR Y MODO PERSONALIZABLE
      if (product.color != null) {
        final colorValue = product.color!;
        if (colorValue == 'custom') {
          _allowCustomColor = true;
        } else if (colorValue.startsWith('custom:')) {
          _allowCustomColor = true;
          final hex = colorValue.substring(7);
          _defaultCustomColor = hex;
          _selectedColor = Color(int.parse('0xFF$hex'));
          _colorHex = colorValue;
        } else {
          // color fijo
          _allowCustomColor = false;
          _colorHex = colorValue;
          _selectedColor = Color(int.parse('0xFF${colorValue.replaceFirst('#', '')}'));
        }
      }
    }
  }

  Future<void> _loadCategories() async {
    final cats = await Provider.of<ProductsService>(context, listen: false).getCategories();
    setState(() => _categories = cats);
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _imageFile = picked);
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Elige el color base'),
        content: SingleChildScrollView(
          child: BlockPicker(
            pickerColor: _selectedColor,
            onColorChanged: (c) {
              setState(() {
                _selectedColor = c;
                final hex = '#${c.value.toRadixString(16).substring(2, 8).toUpperCase()}';
                if (_allowCustomColor) {
                  _colorHex = 'custom:$hex';
                  _defaultCustomColor = hex;
                } else {
                  _colorHex = hex;
                }
              });
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // DETERMINAR EL VALOR FINAL DEL CAMPO color
    String finalColorValue;
    if (_selectedType == 'pintura') {
      if (_allowCustomColor) {
        if (_defaultCustomColor != null) {
          finalColorValue = 'custom:$_defaultCustomColor';
        } else {
          finalColorValue = 'custom';
        }
      } else {
        finalColorValue = _colorHex ?? '#000000';
      }
    } else {
      finalColorValue = '';
    }

    final data = {
      "name": _nameCtrl.text,
      "price": double.parse(_priceCtrl.text),
      "stock": int.parse(_stockCtrl.text),
      "category": _selectedCategory ?? "",
      "type": _selectedType,
      "created_by": Provider.of<PocketBaseService>(context, listen: false).instance.authStore.model!.id,

      // CAMPOS SEGÚN TIPO
      if (_selectedType == 'pintura') "color": finalColorValue,
      if (_selectedType == 'pincel') "strokeWidth": double.tryParse(_strokeWidthCtrl.text) ?? 8.0,
      if (_selectedType == 'lienzo') "size": _sizeCtrl.text,
    };

    try {
      if (_editingId == null) {
        await Provider.of<ProductsService>(context, listen: false).createProduct(data, _imageFile);
      } else {
        await Provider.of<ProductsService>(context, listen: false).updateProduct(_editingId!, data, _imageFile);
      }
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Producto guardado con éxito'), backgroundColor: Colors.green[700]),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editingId == null ? 'Nuevo Producto' : 'Editar Producto'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nombre'), validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _stockCtrl, decoration: const InputDecoration(labelText: 'Stock'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Requerido' : null),
              const SizedBox(height: 16),

              // TIPO
              DropdownButtonFormField<String>(
                value: _selectedType,
                items: ['pintura', 'pincel', 'lienzo'].map((e) => DropdownMenuItem(value: e, child: Text(e[0].toUpperCase() + e.substring(1)))).toList(),
                onChanged: (v) => setState(() => _selectedType = v!),
                decoration: const InputDecoration(labelText: 'Tipo de producto'),
              ),
              const SizedBox(height: 16),

              // CATEGOR.IA
              if (_categories.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: _categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v),
                  decoration: const InputDecoration(labelText: 'Categoría'),
                ),

              const SizedBox(height: 24),

              // CAMPOS ESPECÍFICOS
              if (_selectedType == 'pintura') ...[
                // SWITCH: Permitir color personalizado
                SwitchListTile(
                  title: const Text('Permitir que el cliente elija su color', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Si activas esto, el cliente podrá personalizar el color'),
                  value: _allowCustomColor,
                  activeColor: Colors.deepPurple,
                  onChanged: (v) => setState(() => _allowCustomColor = v),
                ),
                const SizedBox(height: 16),

                // COLOR PICKER
                ElevatedButton.icon(
                  onPressed: _showColorPicker,
                  icon: const Icon(Icons.color_lens),
                  label: Text(_allowCustomColor 
                      ? (_defaultCustomColor != null ? 'Color sugerido: $_defaultCustomColor' : 'Toca para elegir color sugerido')
                      : (_colorHex != null ? 'Color fijo: $_colorHex' : 'Seleccionar color fijo')
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                  ),
                ),

                if (_allowCustomColor)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('El cliente podrá cambiar este color o elegir cualquiera', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
              ],

              if (_selectedType == 'pincel')
                TextFormField(
                  controller: _strokeWidthCtrl,
                  decoration: const InputDecoration(labelText: 'Grosor del pincel (px)', hintText: 'Ej: 8.0'),
                  keyboardType: TextInputType.number,
                ),

              if (_selectedType == 'lienzo')
                TextFormField(controller: _sizeCtrl, decoration: const InputDecoration(labelText: 'Tamaño (ej: 50x70 cm)')),

              const SizedBox(height: 30),

              // IMAGEN
              _imageFile == null
                  ? const Text('Sin imagen seleccionada', style: TextStyle(color: Colors.grey))
                  : ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(File(_imageFile!.path), height: 200, fit: BoxFit.cover)),
              const SizedBox(height: 16),
              ElevatedButton.icon(onPressed: _pickImage, icon: const Icon(Icons.image), label: const Text('Seleccionar imagen')),

              const SizedBox(height: 40),

              // GUARDAR
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white, elevation: 12),
                  child: Text(_editingId == null ? 'CREAR PRODUCTO' : 'GUARDAR CAMBIOS', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}