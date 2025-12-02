// lib/models/order.dart → FUNCIONA CON TU COLECCIÓN ACTUAL
class Order {
  final String id;
  final double total;
  final DateTime created;
  final String status; // ← ahora sí existe

  Order({
    required this.id,
    required this.total,
    required this.created,
    this.status = 'pendiente',
  });

  factory Order.fromRecord(dynamic record) {
    return Order(
      id: record.id,
      total: record.getDouble('total'),
      created: record.getDateTime('created') ?? DateTime.now(),
      status: record.getString('status').isNotEmpty 
          ? record.getString('status') 
          : 'pendiente',
    );
  }
}