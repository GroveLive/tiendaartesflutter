// lib/services/orders_service.dart → VERSIÓN FINAL QUE FUNCIONA EN TODAS LAS VERSIONES
import 'package:pocketbase/pocketbase.dart';

class OrdersService {
  final PocketBase pb;

  OrdersService(this.pb);

  // CREAR ORDEN + ITEMS (MÉTODO 100% SEGURO)
  Future<void> createOrder(double total, List<Map<String, dynamic>> items) async {
    try {
      // 1. Crear la orden
      final orderRecord = await pb.collection('orders').create(
        body: {
          "user": pb.authStore.model!.id,
          "total": total,
          "status": "pendiente", // ← ya tienes el campo
        },
      );

      final String orderId = orderRecord.id;

      // 2. Crear todos los items en paralelo (más rápido y seguro)
      final itemFutures = items.map((item) {
        return pb.collection('order_items').create(
          body: {
            "order": orderId,
            "product": item['product'] as String,
            "quantity": item['quantity'] as int,
            "price": item['price'] as double,
          },
        );
      });

      // Esperamos que todos se creen
      await Future.wait(itemFutures);

      print("ORDEN + ITEMS CREADOS PERFECTO: $orderId");
    } on ClientException catch (e) {
      print("ERROR EN CREATE ORDER: ${e.response}");
      rethrow;
    }
  }

  // MIS ÓRDENES DEL CLIENTE
  Future<List<RecordModel>> getMyOrders() async {
    return await pb.collection('orders').getFullList(
      filter: 'user = "${pb.authStore.model!.id}"',
      expand: 'order_items,order_items.product',
      sort: '-created',
    );
  }

  // TODAS LAS ÓRDENES (PARA ADMIN)
  Future<List<RecordModel>> getAllOrders() async {
    return await pb.collection('orders').getFullList(
      expand: 'user,order_items,order_items.product',
      sort: '-created',
    );
  }
}