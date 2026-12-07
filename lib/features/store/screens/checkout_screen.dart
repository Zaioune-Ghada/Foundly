
import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/store_service.dart';
import '../widgets/cart_item.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color blue = Color(0xFF0A5BF0);
  static const Color navy = Color(0xFF011C6D);
  static const Color background = Color(0xFFF4F8FE);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _wilayaController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  PaymentMethod _paymentMethod = PaymentMethod.dzd;
  bool _isSubmitting = false;

  final StoreService service = StoreService.instance;

  @override
  void dispose() {
    _nameController.dispose();
    _wilayaController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            elevation: 0,
            foregroundColor: navy,
            title: const Text(
              'Your order',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: service.isCartEmpty
              ? _emptyCart()
              : _checkoutBody(),
        );
      },
    );
  }

  Widget _checkoutBody() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Cart items'),
            const SizedBox(height: 14),

            ...service.cart.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AbsorbPointer(
                  absorbing: _isSubmitting,
                  child: CartItemWidget(
                    item: item,
                    onIncrease: () {
                      if (!_isSubmitting) {
                        service.increaseQuantity(item.product.id);
                      }
                    },
                    onDecrease: () {
                      if (!_isSubmitting) {
                        service.decreaseQuantity(item.product.id);
                      }
                    },
                    onRemove: () {
                      if (!_isSubmitting) {
                        service.removeFromCart(item.product.id);
                      }
                    },
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            _sectionTitle('Pay with'),
            const SizedBox(height: 12),
            _paymentSelector(),

            const SizedBox(height: 20),

            _sectionTitle('Delivery'),
            const SizedBox(height: 12),
            _deliveryForm(),

            const SizedBox(height: 15),
            _privacyBanner(),

            const SizedBox(height: 20),
            _summary(),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: blue.withValues(alpha: 0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 23,
                        width: 23,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        _paymentMethod == PaymentMethod.dzd
                            ? 'Send order request · ${service.totalDzd} DZD'
                            : 'Send order request · ${service.totalXp} XP',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _paymentSelector() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6EDFA)),
      ),
      child: Column(
        children: [
          _paymentOption(
            method: PaymentMethod.dzd,
            title: '${service.totalDzd} DZD',
            subtitle: 'Pay on delivery',
            icon: Icons.payments_outlined,
          ),
          const SizedBox(height: 10),
          _paymentOption(
            method: PaymentMethod.xp,
            title: '${service.totalXp} XP',
            subtitle: '${service.xpBalance} XP available',
            icon: Icons.bolt_rounded,
            enabled: service.canPayWithXp(),
          ),
        ],
      ),
    );
  }

  Widget _paymentOption({
    required PaymentMethod method,
    required String title,
    required String subtitle,
    required IconData icon,
    bool enabled = true,
  }) {
    final selected = _paymentMethod == method;

    return InkWell(
      onTap: enabled && !_isSubmitting
          ? () {
              setState(() {
                _paymentMethod = method;
              });
            }
          : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFE8F3FF)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? blue
                : const Color(0xFFE6EDFA),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: enabled ? blue : Colors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: enabled ? navy : Colors.grey,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: enabled
                          ? const Color(0xFF64748B)
                          : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? blue : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _deliveryForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6EDFA)),
      ),
      child: Column(
        children: [
          _field(
            controller: _nameController,
            label: 'Full name',
            hint: 'Your full name',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _wilayaController,
            label: 'Wilaya',
            hint: 'e.g. Algiers',
            icon: Icons.location_city_outlined,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _phoneController,
            label: 'Phone',
            hint: 'Your phone number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _addressController,
            label: 'Street, building, landmark',
            hint: 'Your delivery address',
            icon: Icons.location_on_outlined,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: !_isSubmitting,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }

        if (label == 'Phone' && value.trim().length < 8) {
          return 'Please enter a valid phone number';
        }

        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: blue),
        filled: true,
        fillColor: background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFE6EDFA),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: blue,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _privacyBanner() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F3FF),
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, color: blue),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your phone number is used only to confirm '
              'delivery — it never appears to finders.',
              style: TextStyle(
                color: navy,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6EDFA)),
      ),
      child: Column(
        children: [
          _summaryRow('Items', '${service.cartCount} tags'),
          const SizedBox(height: 10),
          _summaryRow(
            'Payment',
            _paymentMethod == PaymentMethod.dzd
                ? 'Pay on delivery'
                : 'XP',
          ),
          const Divider(height: 25),
          _summaryRow(
            'Total',
            _paymentMethod == PaymentMethod.dzd
                ? '${service.totalDzd} DZD'
                : '${service.totalXp} XP',
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: bold ? navy : const Color(0xFF64748B),
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: navy,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: navy,
        fontSize: 19,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _emptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: Color(0xFF94A3B8),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: navy,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Add some tags to protect the things you love.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Back to store'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitOrder() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (service.isCartEmpty) {
      return;
    }

    if (_paymentMethod == PaymentMethod.xp &&
        !service.canPayWithXp()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have enough XP.'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final order = await service.createOrder(
        paymentMethod: _paymentMethod,
        fullName: _nameController.text.trim(),
        wilaya: _wilayaController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );

      if (!mounted) return;

      _showConfirmation(order);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not submit your order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showConfirmation(StoreOrder order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 75,
                width: 75,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7EF),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF0FA67A),
                  size: 50,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Order request sent!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: navy,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Our team will confirm shortly.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Order ${order.id}',
                style: const TextStyle(
                  color: blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              _timeline(),
              const SizedBox(height: 20),
              Text(
                order.paymentMethod == PaymentMethod.dzd
                    ? '${order.totalDzd} DZD · Pay on delivery'
                    : '${order.totalXp} XP used',
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Back to store'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _timeline() {
    final steps = [
      'Requested',
      'Confirmed by the team',
      'Out for delivery',
      'Delivered',
    ];

    return Column(
      children: List.generate(steps.length, (index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Icon(
                index == 0
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: index == 0 ? blue : const Color(0xFFCBD5E1),
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                steps[index],
                style: TextStyle(
                  color: index == 0
                      ? navy
                      : const Color(0xFF94A3B8),
                  fontWeight: index == 0
                      ? FontWeight.w800
                      : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
