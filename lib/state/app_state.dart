// File: lib/state/app_state.dart

import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../utils/shared_pref_helper.dart';

class AppState extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Product> _products = [];
  List<Product> get products => List.unmodifiable(_products);

  final Set<int> _favoriteIds = {};
  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);

  final Map<int, int> _cart = {};
  Map<int, int> get cart => Map.unmodifiable(_cart);

  Map<String, String?> _address = {};
  Map<String, String?> get address => Map.unmodifiable(_address);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _error = '';
  String get error => _error;

  AppState() {
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prods = await _apiService.fetchProducts();
      _products = prods;
      final favs = await SharedPrefHelper.loadFavorites();
      _favoriteIds.clear();
      _favoriteIds.addAll(favs);
      _address = await SharedPrefHelper.loadAddress();
      _error = '';
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Favorites
  bool isFavorited(int productId) => _favoriteIds.contains(productId);

  void toggleFavorite(Product product) {
    if (_favoriteIds.contains(product.id)) {
      _favoriteIds.remove(product.id);
    } else {
      _favoriteIds.add(product.id);
    }
    SharedPrefHelper.saveFavorites(_favoriteIds.toList());
    notifyListeners();
  }

  List<Product> get favoriteProducts =>
      _products.where((p) => _favoriteIds.contains(p.id)).toList();

  // Cart
  int quantityFor(int productId) => _cart[productId] ?? 0;

  void addToCart(Product product, {int qty = 1}) {
    _cart[product.id] = (_cart[product.id] ?? 0) + qty;
    notifyListeners();
  }

  void removeFromCart(Product product) {
    _cart.remove(product.id);
    notifyListeners();
  }

  void setQuantity(Product product, int qty) {
    if (qty <= 0) {
      _cart.remove(product.id);
    } else {
      _cart[product.id] = qty;
    }
    notifyListeners();
  }

  List<Product> get cartProducts {
    final List<Product> list = [];
    for (var id in _cart.keys) {
      final p = _products.firstWhere((e) => e.id == id,
          orElse: () => Product.empty(id));
      list.add(p);
    }
    return list;
  }

  int get totalCartItems => _cart.values.fold(0, (a, b) => a + b);

  double get cartSubtotal {
    double total = 0;
    for (var entry in _cart.entries) {
      final p = _products.firstWhere((e) => e.id == entry.key,
          orElse: () => Product.empty(entry.key));
      total += p.price * entry.value;
    }
    return total;
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  // Address
  Future<void> saveAddress({
    required String name,
    required String phone,
    required String line1,
    String? line2,
    required String city,
    required String state,
    required String zip,
    required String country,
  }) async {
    await SharedPrefHelper.saveAddress(
      name: name,
      phone: phone,
      line1: line1,
      line2: line2,
      city: city,
      state: state,
      zip: zip,
      country: country,
    );
    _address = await SharedPrefHelper.loadAddress();
    notifyListeners();
  }

  Future<void> loadAddress() async {
    _address = await SharedPrefHelper.loadAddress();
    notifyListeners();
  }

  bool get hasAddress {
    final line1 = _address['line1'];
    final city = _address['city'];
    final country = _address['country'];
    return (line1 != null && line1.isNotEmpty) &&
        (city != null && city.isNotEmpty) &&
        (country != null && country.isNotEmpty);
  }

  // Refresh products
  Future<void> refreshProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prods = await _apiService.fetchProducts();
      _products = prods;
      _error = '';
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
