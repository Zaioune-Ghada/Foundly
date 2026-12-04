import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";

import "../../../core/services/firebase_bootstrap.dart";
import "../../auth/services/auth_service.dart";
import "../models/order.dart";
import "../models/product.dart";

class StoreService extends ChangeNotifier {
  StoreService._();

  static final StoreService instance = StoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  int get xpBalance => AuthService.instance.currentUser?.xp ?? 0;

  final List<StoreOrder> _orders = [];

  final List<Product> products = const [
    Product(
      id: "pet_collar",
      name: "Pet collar tag",
      description:
          "Waterproof, lightweight and adventure-ready. "
          "Perfect for protecting your pet and helping them "
          "get back home safely.",
      category: "Pets",
      priceDzd: 100,
      priceXp: 50,
      icon: "🐾",
      isPopular: true,
    ),
    Product(
      id: "keychain",
      name: "Keychain tag",
      description:
          "Protect your keys, bags, wallets and luggage "
          "with a durable QR tag that opens a private "
          "finder portal.",
      category: "Keys",
      priceDzd: 100,
      priceXp: 50,
      icon: "🔑",
    ),
    Product(
      id: "phone_sticker",
      name: "Phone sticker",
      description:
          "A slim QR sticker that fits under or on your "
          "phone case. Scan it to open a private return "
          "portal without installing an app.",
      category: "Phones",
      priceDzd: 100,
      priceXp: 50,
      icon: "📱",
      isNew: true,
    ),
    Product(
      id: "family_pack",
      name: "Family pack",
      description:
          "Five tags for the whole family. Mix different "
          "tag types and protect the things everyone loves.",
      category: "Family",
      priceDzd: 400,
      priceXp: 250,
      icon: "🎁",
      packSize: 5,
    ),
  ];

  final List<OrderItem> _cart = [];

  List<OrderItem> get cart => List.unmodifiable(_cart);

  List<StoreOrder> get orders => List.unmodifiable(_orders);

  int get cartCount => _cart.fold(0, (acc, item) => acc + item.quantity);

  int get totalDzd => _cart.fold(0, (acc, item) => acc + item.subtotalDzd);

  int get totalXp => _cart.fold(0, (acc, item) => acc + item.subtotalXp);

  bool get isCartEmpty => _cart.isEmpty;

  Product getProductById(String id) =>
      products.firstWhere((product) => product.id == id);

  void addToCart(Product product) {
    final existing = _cart.where((item) => item.product.id == product.id);

    if (existing.isNotEmpty) {
      existing.first.quantity++;
    } else {
      _cart.add(OrderItem(product: product));
    }

    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cart.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void increaseQuantity(String productId) {
    final item = _cart.firstWhere((item) => item.product.id == productId);
    item.quantity++;
    notifyListeners();
  }

  void decreaseQuantity(String productId) {
    final item = _cart.firstWhere((item) => item.product.id == productId);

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
      throw Exception("Your cart is empty.");
    }

    if (paymentMethod == PaymentMethod.xp && totalXp > xpBalance) {
      throw Exception("Not enough XP.");
    }

    final orderId =
        "FND-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";
    final order = StoreOrder(
      id: orderId,
      items: _cart
          .map(
            (item) => OrderItem(product: item.product, quantity: item.quantity),
          )
          .toList(),
      paymentMethod: paymentMethod,
      fullName: fullName,
      wilaya: wilaya,
      phone: phone,
      address: address,
      createdAt: DateTime.now(),
    );

    if (paymentMethod == PaymentMethod.xp) {
      unawaited(AuthService.instance.addXp(-order.totalXp));
    }

    final userId = AuthService.instance.currentUserId ?? "";
    unawaited(_persistOrder(order, userId));

    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();

    return order;
  }

  Future<void> _persistOrder(StoreOrder order, String userId) async {
    await FirebaseBootstrap.ensure();
    await _db.collection("orders").doc(order.id).set({
      "orderId": order.id,
      "userId": userId,
      "paymentMethod": order.paymentMethod.name,
      "fullName": order.fullName,
      "wilaya": order.wilaya,
      "phone": order.phone,
      "address": order.address,
      "totalDzd": order.totalDzd,
      "totalXp": order.totalXp,
      "status": order.status.name,
      "items": order.items
          .map(
            (i) => {
              "productId": i.product.id,
              "name": i.product.name,
              "quantity": i.quantity,
              "priceDzd": i.product.priceDzd,
              "priceXp": i.product.priceXp,
            },
          )
          .toList(),
      "createdAt": Timestamp.fromDate(order.createdAt),
    });
  }
}
