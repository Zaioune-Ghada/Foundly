import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";

import "dart:async";

import "../../notifications/services/notification_service.dart";
import "../../../core/services/firebase_bootstrap.dart";
import "../../../core/services/push_service.dart";
import "../../auth/services/auth_service.dart";
import "../models/order.dart";
import "../models/product.dart";

class StoreService extends ChangeNotifier {
  StoreService._();

  static final StoreService instance = StoreService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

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
          "portal without installing the app.",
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

  int get cartCount => _cart.fold(0, (total, item) => total + item.quantity);

  int get totalDzd => _cart.fold(0, (total, item) => total + item.subtotalDzd);

  int get totalXp => _cart.fold(0, (total, item) => total + item.subtotalXp);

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

  Future<StoreOrder> createOrder({
    required PaymentMethod paymentMethod,
    required String fullName,
    required String wilaya,
    required String phone,
    required String address,
  }) async {
    if (_cart.isEmpty) {
      throw Exception("Your cart is empty.");
    }

    await FirebaseBootstrap.ensure();

    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      throw Exception("You must be logged in to place an order.");
    }

    final userId = firebaseUser.uid;
    final userRef = _db.collection("users").doc(userId);
    final orderRef = _db.collection("orders").doc();

    // Create a snapshot of the cart before starting the transaction.
    final orderItems = _cart
        .map(
          (item) => OrderItem(product: item.product, quantity: item.quantity),
        )
        .toList();

    final order = StoreOrder(
      id: orderRef.id,
      items: orderItems,
      paymentMethod: paymentMethod,
      fullName: fullName,
      wilaya: wilaya,
      phone: phone,
      address: address,
      createdAt: DateTime.now(),
    );

    try {
      await _db.runTransaction((transaction) async {
        // Read the user's Firestore document.
        final userSnapshot = await transaction.get(userRef);

        if (!userSnapshot.exists) {
          throw Exception("Your user profile was not found.");
        }

        final userData = userSnapshot.data()!;
        final currentXp = (userData["xp"] as num?)?.toInt() ?? 0;

        // Check and deduct XP inside the same transaction.
        if (paymentMethod == PaymentMethod.xp) {
          if (currentXp < order.totalXp) {
            throw Exception("Not enough XP.");
          }

          transaction.update(userRef, {"xp": currentXp - order.totalXp});
        }

        // Save the order.
        transaction.set(orderRef, {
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
          "items": order.items.map((item) {
            return {
              "productId": item.product.id,
              "name": item.product.name,
              "quantity": item.quantity,
              "priceDzd": item.product.priceDzd,
              "priceXp": item.product.priceXp,
            };
          }).toList(),
          "createdAt": FieldValue.serverTimestamp(),
        });
      });

      // Only update the local cart after Firestore succeeds.
      _orders.insert(0, order);
      final notificationId = await NotificationService.instance.push(
        userId,
        type: "order",
        title: "Order confirmed",
        body:
            "Order FND-${order.id.substring(0, 4).toUpperCase()} is being prepared.",
      );
      if (notificationId != null) {
        unawaited(
          PushService.instance.notify(
            recipientUid: userId,
            notificationId: notificationId,
          ),
        );
      }
      _cart.clear();
      notifyListeners();

      return order;
    } on FirebaseException catch (e) {
      throw Exception("Could not place your order: ${e.message ?? e.code}");
    }
  }
}
