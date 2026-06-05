// File: lib/screens/account_screen.dart

import 'package:ecommerce/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ignore: duplicate_import
import 'package:ecommerce/state/app_state.dart';
import 'wishlist_screen.dart';
import 'address_screen.dart';
import '../utils/shared_pref_helper.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String _name = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = await SharedPrefHelper.getUser();
    if (mounted) {
      setState(() {
        _name = user['name'] ?? '';
        _email = user['email'] ?? '';
      });
    }
  }

  void _showPlaceholder(String title) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
                title: Text(title),
                content: const Text(
                    'This feature is not implemented yet in the demo.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'))
                ]));
  }

  void _openWishlist() {
    final appState = context.read<AppState>();
    final wishlistProducts = appState.favoriteProducts;
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => WishlistScreen(
                  wishlistItems: wishlistProducts,
                  onRemoveFromWishlist: (product) =>
                      appState.toggleFavorite(product),
                  onAddToCart: (product) => appState.addToCart(product),
                )));
  }

  Future<void> _openAddressManager() async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (context) => const AddressScreen()));
    await context.read<AppState>().loadAddress();
  }

  Future<void> _changeLanguage() async {
    final selected = await showDialog<String>(
        context: context,
        builder: (context) =>
            SimpleDialog(title: const Text('Select Language'), children: [
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, 'English'),
                  child: const Text('English')),
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, 'हिन्दी'),
                  child: const Text('हिन्दी')),
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, 'தமிழ்'),
                  child: const Text('தமிழ்')),
            ]));
    if (selected != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Language set to $selected')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final address = appState.address;
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(children: [
          Row(children: [
            CircleAvatar(
                radius: 36,
                backgroundColor: const Color(0xFF6366F1).withOpacity(0.12),
                child: Text(_name.isNotEmpty ? _name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                        fontSize: 28, color: Color(0xFF6366F1)))),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(_name.isNotEmpty ? _name : 'Guest User',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(_email.isNotEmpty ? _email : 'No email set',
                      style: TextStyle(color: Colors.grey.shade600))
                ])),
            TextButton(
                onPressed: () => _showPlaceholder('Manage Account'),
                child: const Text('Edit')),
          ]),
          const SizedBox(height: 20),
          Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                ListTile(
                    leading: const Icon(Icons.help_outline,
                        color: Color(0xFF6366F1)),
                    title: const Text('Help Center'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPlaceholder('Help Center')),
                const Divider(height: 1),
                ListTile(
                    leading: const Icon(Icons.card_giftcard_outlined,
                        color: Color(0xFF6366F1)),
                    title: const Text('Refer & Earn'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPlaceholder('Refer & Earn')),
                const Divider(height: 1),
                ListTile(
                    leading: const Icon(Icons.favorite_border,
                        color: Color(0xFFF43F5E)),
                    title: const Text('Wishlisted Products'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _openWishlist),
                const Divider(height: 1),
                ListTile(
                    leading: const Icon(Icons.language_outlined,
                        color: Color(0xFF6366F1)),
                    title: const Text('Change Language'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _changeLanguage),
                const Divider(height: 1),
                ListTile(
                    leading: const Icon(Icons.receipt_long_outlined,
                        color: Color(0xFF6366F1)),
                    title: const Text('My Orders'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPlaceholder('My Orders')),
                const Divider(height: 1),
                ListTile(
                    leading: const Icon(Icons.gavel_outlined,
                        color: Color(0xFF6366F1)),
                    title: const Text('Legal & Policies'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPlaceholder('Legal & Policies')),
                const Divider(height: 1),
                ListTile(
                    leading: const Icon(Icons.manage_accounts_outlined,
                        color: Color(0xFF6366F1)),
                    title: const Text('Manage Account'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showPlaceholder('Manage Account')),
                const Divider(height: 1),
                ListTile(
                    leading: const Icon(Icons.location_on_outlined,
                        color: Color(0xFF6366F1)),
                    title: const Text('Manage Address'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _openAddressManager),
              ])),
          const SizedBox(height: 24),
          ElevatedButton.icon(
              onPressed: () async {
                await SharedPrefHelper.clearSession();
                Navigator.pushNamedAndRemoveUntil(
                    context, '/', (route) => false);
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF43F5E))),
        ]),
      ),
    );
  }
}
