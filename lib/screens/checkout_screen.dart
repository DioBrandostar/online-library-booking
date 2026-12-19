import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _notesController = TextEditingController();

  final OrderService _orderService = OrderService();

  String _paymentMethod = 'cod';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final auth = context.read<AuthProvider>();
      _nameController.text = auth.displayName;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder({required bool onlineSuccess}) async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    if (_paymentMethod == 'online_demo' && !onlineSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Demo payment failed. Your cart has not been changed.',
          ),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final cart = context.read<CartService>();

    if (cart.items.isEmpty) return;

    setState(() => _isSubmitting = true);

    final result = await _orderService.placeOrder(
      userId: auth.uid,
      items: cart.items,
      customerName: _nameController.text.trim(),
      email: auth.email,
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      notes: _notesController.text.trim(),
      paymentMethod: _paymentMethod,
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
      return;
    }

    cart.clear();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppTheme.teal,
          size: 55,
        ),
        title: const Text('Order confirmed!'),
        content: Text(
          'Your order has been placed successfully.\n\n'
          'Order ID: ${result.orderId}\n\n'
          '${_paymentMethod == 'cod' ? 'Payment is due upon delivery.' : 'Demo payment successful. No real money was charged.'}',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Continue shopping'),
          ),
        ],
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Consumer<CartService>(
        builder: (context, cart, child) {
          if (cart.items.isEmpty) {
            return const Center(
              child: Text('Your cart is empty.'),
            );
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Delivery information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 7) {
                      return 'Enter a valid phone number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Street address',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _cityController,
                  decoration: const InputDecoration(
                    labelText: 'City / Governorate',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Delivery notes (optional)',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Payment method',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 12),
                RadioGroup<String>(
                  groupValue: _paymentMethod,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _paymentMethod = value;
                      });
                    }
                  },
                  child: const Column(
                    children: [
                      RadioListTile<String>(
                        value: 'cod',
                        title: Text('Cash on Delivery'),
                        subtitle: Text(
                          'Pay when your order arrives',
                        ),
                      ),
                      RadioListTile<String>(
                        value: 'online_demo',
                        title: Text('Online Payment (Demo)'),
                        subtitle: Text(
                          'Simulate a successful or failed payment',
                        ),
                      ),
                    ],
                  ),
                ),
                if (_paymentMethod == 'online_demo')
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.paper,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'This is a university project demonstration. '
                      'Choose a simulated result below.',
                      style: TextStyle(
                        color: AppTheme.muted,
                        height: 1.5,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                const Text(
                  'Order summary',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 12),
                ...cart.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.book.title} × ${item.quantity}',
                          ),
                        ),
                        Text(
                          'EGP ${(item.totalInPiastres / 100).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'EGP ${(cart.totalInPiastres / 100).toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                        color: AppTheme.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (_paymentMethod == 'cod')
                  FilledButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => _placeOrder(onlineSuccess: false),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      _isSubmitting ? 'Placing order...' : 'Place COD Order',
                    ),
                  )
                else ...[
                  FilledButton.icon(
                    onPressed: _isSubmitting
                        ? null
                        : () => _placeOrder(onlineSuccess: true),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Simulate Successful Payment'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _isSubmitting
                        ? null
                        : () => _placeOrder(onlineSuccess: false),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Simulate Failed Payment'),
                  ),
                ],
                if (_isSubmitting) ...[
                  const SizedBox(height: 16),
                  const Center(child: CircularProgressIndicator()),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
