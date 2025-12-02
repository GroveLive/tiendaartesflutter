import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home_page.dart';
import 'pages/admin/admin_dashboard.dart';
import 'pages/admin/product_list_page.dart';
import 'pages/admin/product_form_page.dart';
import 'pages/client/store_page.dart';
import 'pages/client/cart_page.dart';
import 'pages/client/order_list_page.dart';
import 'pages/utils/brush_test_canvas.dart';
import 'pages/utils/color_picker_page.dart';

final Map<String, WidgetBuilder> routes = {

  '/login': (_) => const LoginPage(),
  '/register': (_) => const RegisterPage(),
  '/home': (_) => const HomePage(),
  '/admin/dashboard': (_) => const AdminDashboard(),
  '/admin/products': (_) => const ProductListPage(),
  '/admin/product-form': (_) => const ProductFormPage(),
  '/client/store': (_) => const StorePage(),
  '/client/cart': (_) => const CartPage(),
  '/client/orders': (_) => const OrderListPage(),
  '/utils/brush-test': (_) => const BrushTestCanvas(),
  '/utils/color-picker': (_) => ColorPickerPage(
        onColorSelected: (color) {
         
        },
      ),
};