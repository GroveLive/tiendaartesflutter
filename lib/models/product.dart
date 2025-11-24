// lib/models/product.dart → VERSIÓN FINAL INMORTAL (FUNCIONA CON TODO LO QUE TENÉS)
import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final int stock;
  final String type;
  final String? categoryName;

  final double? strokeWidth;
  final String? color;
  final String? size;
  final String? colorHex;
  final String? categoryId; // ← para el admin

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.stock,
    required this.type,
    this.categoryName,
    this.strokeWidth,
    this.color,
    this.size,
    this.colorHex,
    this.categoryId,
  });

  factory Product.fromRecord(RecordModel record) {
    final String fileName = record.getStringValue('image'); // ← EL CAMPO REAL ES "image"
    final String baseUrl = 'https://pocketbase.axchisan.com'; // ← TU DOMINIO

    final String imageUrl = fileName.isNotEmpty
        ? '$baseUrl/api/files/${record.collectionId}/${record.id}/$fileName?thumb=0x600'
        : 'https://via.placeholder.com/400';

    return Product(
      id: record.id,
      name: record.getStringValue('name'),
      price: record.getDoubleValue('price'),
      imageUrl: imageUrl,
      stock: record.getIntValue('stock'),
      type: record.getStringValue('type'),
      categoryName: record.data['categoryName'] as String?,
      categoryId: record.getStringValue('category'),

      strokeWidth: record.getDoubleValue('strokeWidth'),
      color: record.getStringValue('color'),
      size: record.getStringValue('size'),
      colorHex: record.getStringValue('colorHex'),
    );
  }

  // MÉTODOS SEGUROS (NUNCA FALLAN)
  double get safeStrokeWidth => strokeWidth ?? (size != null ? (double.tryParse(size!) ?? 8.0) : 8.0);

  Color get safeColor {
    if (color != null && color!.length == 7 && color!.startsWith('#')) {
      try {
        return Color(int.parse(color!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }
    if (colorHex != null && colorHex!.startsWith('#')) {
      try {
        return Color(int.parse(colorHex!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }
    return Colors.black;
  }
}