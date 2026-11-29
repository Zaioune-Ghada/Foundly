
import 'product.dart';

enum PaymentMethod { dzd, xp }

enum OrderStatus {
  requested,
  confirmed,
  outForDelivery,
  delivered,
}

class OrderItem {
  final Product product;
  int quantity;

  OrderItem({
    required this.product,
    this.quantity = 1,
  });

  int get subtotalDzd => product.priceDzd * quantity;
  int get subtotalXp => product.priceXp * quantity;
}

class StoreOrder {
  final String id;
  final List<OrderItem> items;
  final PaymentMethod paymentMethod;
  final String fullName;
  final String wilaya;
  final String phone;
  final String address;
  final DateTime createdAt;
  final OrderStatus status;

  StoreOrder({
    required this.id,
    required this.items,
    required this.paymentMethod,
    required this.fullName,
    required this.wilaya,
    required this.phone,
    required this.address,
    required this.createdAt,
    this.status = OrderStatus.requested,
  });

  int get totalDzd =>
      items.fold(0, (sum, item) => sum + item.subtotalDzd);

  int get totalXp =>
      items.fold(0, (sum, item) => sum + item.subtotalXp);

  int get totalTags =>
      items.fold(0, (sum, item) => sum + item.quantity);
}
