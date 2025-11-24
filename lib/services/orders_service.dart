// lib/services/orders_service.dart → VERSIÓN QUE FUNCIONA EN POCKETBASE 0.18.1 (SIN getOne)
import 'package:pocketbase/pocketbase.dart';

class OrdersService {
  final PocketBase pb;

  OrdersService(this.pb);

  Future<void> createOrder(double total, List<Map<String, dynamic>> items) async {
    try {
      // 1. Crear la orden (esto SÍ funciona aunque getOne falle)
      final orderRecord = await pb.collection('orders').create(
        body: {
          "user": pb.authStore.model!.id,
          "total": total,
        },
      );

      // 2. USAR DIRECTO EL ID QUE DEVUELVE create() → ESTE SÍ ES VÁLIDO
      final String orderId = orderRecord.id;
      print("Orden creada con ID válido: $orderId");

      // 3. Pequeña espera para que PocketBase lo "commite" (300ms es suficiente)
      await Future.delayed(const Duration(milliseconds: 300));

      // 4. Crear items uno por uno con el ID directo
      for (final item in items) {
        await pb.collection('order_items').create(
          body: {
            "order": orderId,
            "product": item['product'] as String,
            "quantity": item['quantity'] as int,
            "price": item['price'] as double,
          },
        );
        print("Item creado con order: $orderId");
      }

      print("¡COMPRA COMPLETA SIN ERRORES!");
    } on ClientException catch (e) {
      print("ERROR FINAL:");
      print(e.response);
      rethrow;
    }
  }

  Future<List<RecordModel>> getMyOrders() async {
    return await pb.collection('orders').getFullList(
      filter: 'user = "${pb.authStore.model!.id}"',
      expand: 'order_items,order_items.product',
      sort: '-created',
    );
  }
}