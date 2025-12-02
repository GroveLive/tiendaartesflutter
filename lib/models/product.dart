// lib/models/product.dart → VERSIÓN FINAL 100% COMPATIBLE CON EL STORE_PAGE QUE TE PASÉ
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
  final String? color;      // ← #FF0066 | custom | custom:#FF0066
  final String? size;
  final String? categoryId;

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
    this.categoryId,
  });

  factory Product.fromRecord(RecordModel record) {
    final String fileName = record.getStringValue('image');
    final String baseUrl = 'https://pocketbase.axchisan.com';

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
    );
  }

  // NUEVO: SABER SI ES PERSONALIZABLE
  bool get isColorCustomizable =>
      color == 'custom' || (color?.startsWith('custom:') == true);

  // NUEVO: COLOR PARA MOSTRAR EN LA UI (nunca falla)
  Color get displayColor {
    if (color == null || color!.isEmpty) return Colors.grey;

    if (color == 'custom') {
      return Colors.grey[700]!;
    }

    if (color!.startsWith('custom:')) {
      final hex = color!.substring(7);
      try {
        return Color(int.parse('0xFF$hex'));
      } catch (_) {
        return Colors.purple;
      }
    }

    if (color!.length == 7 && color!.startsWith('#')) {
      try {
        return Color(int.parse('0xFF${color!.substring(1)}'));
      } catch (_) {
        return Colors.black;
      }
    }

    return Colors.black;
  }

  // Para pinceles (compatible con tu BrushTestCanvas)
  double get safeStrokeWidth => strokeWidth ?? 8.0;

  // Color seguro para pinceles (si no tiene color, usa negro)
  Color get safeColor => displayColor;

  // MÉTODO copyWith → PARA CREAR PRODUCTO PERSONALIZADO SIN ERRORES
  Product copyWith({
    String? name,
    double? price,
    String? color,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl,
      stock: stock,
      type: type,
      categoryName: categoryName,
      strokeWidth: strokeWidth,
      color: color ?? this.color,
      size: size,
      categoryId: categoryId,
    );
  }
}