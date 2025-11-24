import 'package:flutter/material.dart';

import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home_page.dart';

// ADMIN
import 'pages/admin/admin_dashboard.dart';
import 'pages/admin/product_list_page.dart';
import 'pages/admin/product_form_page.dart';

// CLIENT
import 'pages/client/store_page.dart';
import 'pages/client/cart_page.dart';
import 'pages/client/order_list_page.dart';

// UTILS (opcional: canvas y color picker)
import 'pages/utils/brush_test_canvas.dart';
import 'pages/utils/color_picker_page.dart';

final Map<String, WidgetBuilder> routes = {
  // Auth
  '/login': (_) => const LoginPage(),
  '/register': (_) => const RegisterPage(),
  '/home': (_) => const HomePage(),

  // Admin
  '/admin/dashboard': (_) => const AdminDashboard(),
  '/admin/products': (_) => const ProductListPage(),
  '/admin/product-form': (_) => const ProductFormPage(),

  // Cliente
  '/client/store': (_) => const StorePage(),
  '/client/cart': (_) => const CartPage(),
  '/client/orders': (_) => const OrderListPage(),

  // Utils (extras para impresionar)
  '/utils/brush-test': (_) => const BrushTestCanvas(),
  '/utils/color-picker': (_) => ColorPickerPage(
        onColorSelected: (color) {
          // Aquí puedes usar el color seleccionado si lo llamas desde otro lado
        },
      ),
};