// File: lib/screens/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../state/app_state.dart';

class CartScreen extends StatefulWidget {
  final List<Product> cartItems;
  final VoidCallback onOrderPlaced;
  final VoidCallback onUpdate;

  const CartScreen({
    super.key,
    required this.cartItems,
    required this.onOrderPlaced,
    required this.onUpdate,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Local quantities map mirrors provider cart for UI convenience
  final Map<int, int> _localQuantities = {};
  Map<String, String?> _savedAddress = {};

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    for (var p in widget.cartItems) {
      _localQuantities[p.id] = appState.quantityFor(p.id);
      if (_localQuantities[p.id] == 0) _localQuantities[p.id] = 1;
    }
    _loadSavedAddress();
  }

  Future<void> _loadSavedAddress() async {
    final appState = context.read<AppState>();
    await appState.loadAddress();
    if (mounted) {
      setState(() {
        _savedAddress = appState.address;
      });
    }
  }

  double get _subtotal {
    final appState = context.read<AppState>();
    return appState.cartSubtotal;
  }

  int get _totalItems {
    final appState = context.read<AppState>();
    return appState.totalCartItems;
  }

  Future<void> _ensureAddressAndPlaceOrder() async {
    final appState = context.read<AppState>();
    if (appState.hasAddress) {
      _showOrderPlacedDialog();
    } else {
      await _showAddressFormDialog();
    }
  }

  void _showOrderPlacedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF6366F1), size: 64),
            SizedBox(height: 16),
            Text('Order Placed!',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
            'Your order has been placed successfully. Thank you for shopping with us!',
            textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onOrderPlaced();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Great'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddressFormDialog({bool prefill = false}) async {
    final _formKey = GlobalKey<FormState>();
    final appState = context.read<AppState>();
    final nameController =
        TextEditingController(text: prefill ? _savedAddress['name'] ?? '' : '');
    final phoneController = TextEditingController(
        text: prefill ? _savedAddress['phone'] ?? '' : '');
    final line1Controller = TextEditingController(
        text: prefill ? _savedAddress['line1'] ?? '' : '');
    final line2Controller = TextEditingController(
        text: prefill ? _savedAddress['line2'] ?? '' : '');
    final cityController =
        TextEditingController(text: prefill ? _savedAddress['city'] ?? '' : '');
    final stateController = TextEditingController(
        text: prefill ? _savedAddress['state'] ?? '' : '');
    final zipController =
        TextEditingController(text: prefill ? _savedAddress['zip'] ?? '' : '');
    final countryController = TextEditingController(
        text: prefill ? _savedAddress['country'] ?? '' : '');

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title:
              Text(prefill ? 'Edit Delivery Address' : 'Add Delivery Address'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter name'
                        : null),
                const SizedBox(height: 8),
                TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: 'Phone number'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter phone'
                        : null),
                const SizedBox(height: 8),
                TextFormField(
                    controller: line1Controller,
                    decoration:
                        const InputDecoration(labelText: 'Address line 1'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter address'
                        : null),
                const SizedBox(height: 8),
                TextFormField(
                    controller: line2Controller,
                    decoration: const InputDecoration(
                        labelText: 'Address line 2 (optional)')),
                const SizedBox(height: 8),
                TextFormField(
                    controller: cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter city'
                        : null),
                const SizedBox(height: 8),
                TextFormField(
                    controller: stateController,
                    decoration:
                        const InputDecoration(labelText: 'State / Province'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter state'
                        : null),
                const SizedBox(height: 8),
                TextFormField(
                    controller: zipController,
                    decoration:
                        const InputDecoration(labelText: 'ZIP / Postal code'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter ZIP'
                        : null),
                const SizedBox(height: 8),
                TextFormField(
                    controller: countryController,
                    decoration: const InputDecoration(labelText: 'Country'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter country'
                        : null),
              ]),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState?.validate() ?? false) {
                  await appState.saveAddress(
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                    line1: line1Controller.text.trim(),
                    line2: line2Controller.text.trim(),
                    city: cityController.text.trim(),
                    state: stateController.text.trim(),
                    zip: zipController.text.trim(),
                    country: countryController.text.trim(),
                  );
                  await _loadSavedAddress();
                  Navigator.pop(context);
                  _showOrderPlacedDialog();
                }
              },
              child: const Text('Save & Place Order'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _editAddress() async {
    await _showAddressFormDialog(prefill: true);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final sub = appState.cartSubtotal;
    final shipping = sub > 50 ? 0.00 : (sub > 0 ? 5.99 : 0.00);
    final tax = sub * 0.08;
    final total = sub + shipping + tax;

    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: appState.cartProducts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withOpacity(0.08),
                              shape: BoxShape.circle),
                          child: const Icon(Icons.shopping_bag_outlined,
                              size: 72, color: Color(0xFF6366F1))),
                      const SizedBox(height: 24),
                      const Text('Your Cart is Empty',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A))),
                      const SizedBox(height: 8),
                      Text(
                          'Looks like you haven\'t added any items to your shopping cart yet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.grey.shade500, height: 1.4)),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, size: 18),
                          label: const Text('Start Shopping')),
                    ]),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: appState.cartProducts.length,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemBuilder: (context, index) {
                      final product = appState.cartProducts[index];
                      final qty = appState.quantityFor(product.id);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: Colors.grey.shade100, width: 1),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4))
                            ]),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(children: [
                            Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.grey.shade100)),
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(product.thumbnail,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error,
                                                stackTrace) =>
                                            const Icon(
                                                Icons.broken_image_outlined)))),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(product.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15)),
                                    const SizedBox(height: 4),
                                    Text(product.brand,
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade500,
                                            fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 8),
                                    Text(
                                        '\$${product.price.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF6366F1),
                                            fontSize: 15)),
                                  ]),
                            ),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Color(0xFFF43F5E), size: 20),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () {
                                        appState.removeFromCart(product);
                                        widget.onUpdate();
                                      }),
                                  const SizedBox(height: 12),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.grey.shade50,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                            color: Colors.grey.shade200)),
                                    child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                              icon: const Icon(Icons.remove,
                                                  size: 14),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(
                                                  minWidth: 28, minHeight: 28),
                                              onPressed: () {
                                                final current = appState
                                                    .quantityFor(product.id);
                                                if (current > 1) {
                                                  appState.setQuantity(
                                                      product, current - 1);
                                                } else {
                                                  appState
                                                      .removeFromCart(product);
                                                }
                                                widget.onUpdate();
                                              }),
                                          Text('${qty}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13)),
                                          IconButton(
                                              icon: const Icon(Icons.add,
                                                  size: 14),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(
                                                  minWidth: 28, minHeight: 28),
                                              onPressed: () {
                                                final current = appState
                                                    .quantityFor(product.id);
                                                appState.setQuantity(
                                                    product, current + 1);
                                                widget.onUpdate();
                                              }),
                                        ]),
                                  ),
                                ]),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 15,
                            offset: const Offset(0, -4))
                      ]),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Order Summary',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        if ((appState.address['line1'] ?? '').isNotEmpty)
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Icon(Icons.location_on_outlined,
                                      size: 18, color: Color(0xFF6366F1)),
                                  const SizedBox(width: 8),
                                  const Text('Delivery to',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  const Spacer(),
                                  TextButton(
                                      onPressed: _editAddress,
                                      child: const Text('Change')),
                                ]),
                                Text(
                                    '${appState.address['name'] ?? ''} • ${appState.address['phone'] ?? ''}',
                                    style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 13)),
                                Text(
                                    '${appState.address['line1'] ?? ''}${(appState.address['line2'] ?? '').isNotEmpty ? ', ${appState.address['line2']}' : ''}, ${appState.address['city'] ?? ''}, ${appState.address['state'] ?? ''} ${appState.address['zip'] ?? ''}, ${appState.address['country'] ?? ''}',
                                    style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 13)),
                                const SizedBox(height: 12),
                              ])
                        else
                          Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Row(children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 18, color: Color(0xFF6366F1)),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(
                                        'No delivery address saved. You will be prompted to add one when placing your first order.',
                                        style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13))),
                              ])),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Subtotal ($_totalItems items)',
                                  style:
                                      TextStyle(color: Colors.grey.shade600)),
                              Text('\$${sub.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600))
                            ]),
                        const SizedBox(height: 8),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Shipping Fee',
                                  style:
                                      TextStyle(color: Colors.grey.shade600)),
                              Text(
                                  shipping == 0.0
                                      ? 'FREE'
                                      : '\$${shipping.toStringAsFixed(2)}',
                                  style: TextStyle(
                                      color: shipping == 0.0
                                          ? Colors.green
                                          : const Color(0xFF0F172A),
                                      fontWeight: FontWeight.w600))
                            ]),
                        const SizedBox(height: 8),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Estimated Tax (8%)',
                                  style:
                                      TextStyle(color: Colors.grey.shade600)),
                              Text('\$${tax.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600))
                            ]),
                        const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.0),
                            child:
                                Divider(height: 1, color: Color(0xFFF1F5F9))),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Amount',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              Text('\$${total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      color: Color(0xFF6366F1),
                                      fontWeight: FontWeight.w900))
                            ]),
                        const SizedBox(height: 18),
                        Row(children: [
                          Expanded(
                              child: OutlinedButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Continue'))),
                          const SizedBox(width: 12),
                          Expanded(
                              child: ElevatedButton(
                                  onPressed: _ensureAddressAndPlaceOrder,
                                  child: const Text('Place Order'))),
                        ]),
                      ]),
                ),
              ],
            ),
    );
  }
}
