// File: lib/screens/address_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _line1 = TextEditingController();
  final _line2 = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _zip = TextEditingController();
  final _country = TextEditingController();

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final appState = context.read<AppState>();
    await appState.loadAddress();
    final addr = appState.address;
    _name.text = addr['name'] ?? '';
    _phone.text = addr['phone'] ?? '';
    _line1.text = addr['line1'] ?? '';
    _line2.text = addr['line2'] ?? '';
    _city.text = addr['city'] ?? '';
    _state.text = addr['state'] ?? '';
    _zip.text = addr['zip'] ?? '';
    _country.text = addr['country'] ?? '';
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final appState = context.read<AppState>();
    await appState.saveAddress(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      line1: _line1.text.trim(),
      line2: _line2.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      zip: _zip.text.trim(),
      country: _country.text.trim(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Address saved')));
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _line1.dispose();
    _line2.dispose();
    _city.dispose();
    _state.dispose();
    _zip.dispose();
    _country.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Address')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter name' : null),
            const SizedBox(height: 8),
            TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter phone' : null),
            const SizedBox(height: 8),
            TextFormField(
                controller: _line1,
                decoration: const InputDecoration(labelText: 'Address line 1'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter address' : null),
            const SizedBox(height: 8),
            TextFormField(
                controller: _line2,
                decoration: const InputDecoration(
                    labelText: 'Address line 2 (optional)')),
            const SizedBox(height: 8),
            TextFormField(
                controller: _city,
                decoration: const InputDecoration(labelText: 'City'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter city' : null),
            const SizedBox(height: 8),
            TextFormField(
                controller: _state,
                decoration:
                    const InputDecoration(labelText: 'State / Province'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter state' : null),
            const SizedBox(height: 8),
            TextFormField(
                controller: _zip,
                decoration:
                    const InputDecoration(labelText: 'ZIP / Postal code'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter ZIP' : null),
            const SizedBox(height: 8),
            TextFormField(
                controller: _country,
                decoration: const InputDecoration(labelText: 'Country'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter country' : null),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('Save Address')),
          ]),
        ),
      ),
    );
  }
}
