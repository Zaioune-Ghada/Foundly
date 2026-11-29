
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/order.dart';

class StoreService extends ChangeNotifier {
  StoreService._();

  static final StoreService instance = StoreService._();

  int xpBalance = 120;

  final List<StoreOrder> _orders = [];

  final List<Product> products = const [
    Product(
      id: 'pet_collar',
      name: 'Pet collar tag',
      description:
          'Waterproof, lightweight and adventure-ready. '
          'Perfect for protecting your pet and helping them '
          'get back home safely.',
      category: 'Pets',
      priceDzd: 100,
      priceXp: 50,
      icon: '🐾',
      isPopular: true,
    ),
    Product(
      id: 'keychain',
      name: 'Keychain tag',
      description:
          'Protect your keys, bags, wallets and luggage '
          'with a durable QR tag that opens a private '
          'finder portal.',
      category: 'Keys',
      priceDzd: 100,
      priceXp: 50,
      icon: '🔑',
    ),
    Product(
      id: 'phone_sticker',
      name: 'Phone sticker',
      description:
          'A slim QR sticker that fits under or on your '
          'phone case. Scan it to open a private return '
          'portal without installing an app.',
      category: 'Phones',
      priceDzd: 100,
      priceXp: 50,
      icon: '📱',
      isNew: true,
    ),
    Product(
      id: 'family_pack',
      name: 'Family pack',
      description:
          'Five tags for the whole family. Mix different '
          'tag types and protect the things everyone loves.',
      category: 'Family',
      priceDzd: 400,
      priceXp: 250,
      icon: '🎁',
      packSize: 5,
    ),
  ];

  final List<OrderItem> _cart = [];

  List<OrderItem> get cart => List.unmodifiable(_cart);

  List<StoreOrder> get orders => List.unmodifiable(_orders);

  int get cartCount =>
      _cart.fold(0, (sum, item) => sum + item.quantity);

  int get totalDzd =>
      _cart.fold(0, (sum, item) => sum + item.subtotalDzd);

  int get totalXp =>
      _cart.fold(0, (sum, item) => sum + item.subtotalXp);

  bool get isCartEmpty => _cart.isEmpty;

  Product getProductById(String id) =>
      products.firstWhere((product) => product.id == id);

  void addToCart(Product product) {
    final existing = _cart.where(
      (item) => item.product.id == product.id,
    );

    if (existing.isNotEmpty) {
      existing.first.quantity++;
    } else {
      _cart.add(OrderItem(product: product));
    }

    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.removeWhere(
      (item) => item.product.id == productId,
    );

    notifyListeners();
  }

  void increaseQuantity(String productId) {
    final item = _cart.firstWhere(
      (item) => item.product.id == productId,
    );

    item.quantity++;
    notifyListeners();
  }

  void decreaseQuantity(String productId) {
    final item = _cart.firstWhere(
      (item) => item.product.id == productId,
    );

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      removeFromCart(productId);
      return;
    }

    notifyListeners();
  }

  bool canPayWithXp() => totalXp <= xpBalance;

  StoreOrder createOrder({
    required PaymentMethod paymentMethod,
    required String fullName,
    required String wilaya,
    required String phone,
    required String address,
  }) {
    if (_cart.isEmpty) {
      throw Exception('Your cart is empty.');
    }

    if (paymentMethod == PaymentMethod.xp &&
        totalXp > xpBalance) {
      throw Exception('Not enough XP.');
    }

    final order = StoreOrder(
      id: 'FND-${(_orders.length + 1).toString().padLeft(4, '0')}',
      items: _cart.map((item) {
        return OrderItem(
          product: item.product,
          quantity: item.quantity,
        );
      }).toList(),
      paymentMethod: paymentMethod,
      fullName: fullName,
      wilaya: wilaya,
      phone: phone,
      address: address,
      createdAt: DateTime.now(),
    );

    if (paymentMethod == PaymentMethod.xp) {
      xpBalance -= order.totalXp;
    }

    _orders.insert(0, order);
    _cart.clear();

    notifyListeners();

    return order;
  }
}
