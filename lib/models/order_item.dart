class OrderItem {
  final String productId;
  final String name;
  final int quantity;
  final double price;
  final String? imageUrl;

  OrderItem({required this.productId, required this.name, required this.quantity, required this.price, this.imageUrl});
}