import 'package:pocketbase/pocketbase.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;   // ← ESTE ES EL IMPORT QUE FALTABA
import '../models/product.dart';
import '../models/category.dart';

class ProductsService {
  final PocketBase pb;

  ProductsService(this.pb);

  Future<List<Product>> getAll() async {
    final records = await pb.collection('products').getFullList(
      sort: '-created',
      expand: 'category',
    );
    return records.map((r) => Product.fromRecord(r)).toList();
  }

  Future<List<Category>> getCategories() async {
    final records = await pb.collection('categories').getFullList();
    return records.map((r) => Category.fromRecord(r.toJson())).toList();
  }

  Future<void> createProduct(Map<String, dynamic> data, XFile? file) async {
    final List<http.MultipartFile> files = [];
    if (file != null) {
      files.add(await http.MultipartFile.fromPath('image', file.path));
    }
    await pb.collection('products').create(body: data, files: files);
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data, XFile? file) async {
    final List<http.MultipartFile> files = [];
    if (file != null) {
      files.add(await http.MultipartFile.fromPath('image', file.path));
    }
    await pb.collection('products').update(id, body: data, files: files);
  }

  Future<void> deleteProduct(String id) async {
    await pb.collection('products').delete(id);
  }
}