import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:provider/provider.dart';
import '../services/pocketbase_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final pb = Provider.of<PocketBaseService>(context).instance;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!pb.authStore.isValid) {
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      final role = (pb.authStore.model as RecordModel).getStringValue('role');
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin/products');
      } else {
        Navigator.pushReplacementNamed(context, '/client/store');
      }
    });

    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}