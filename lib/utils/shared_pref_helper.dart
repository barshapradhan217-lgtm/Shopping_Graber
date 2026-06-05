// File: lib/utils/shared_pref_helper.dart

import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefHelper {
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyUserName = 'userName';
  static const String keyUserEmail = 'userEmail';
  static const String keyUserPassword = 'userPassword';

  // Favorites key
  static const String keyFavorites = 'favorites';

  // Address keys
  static const String keyAddressName = 'address_name';
  static const String keyAddressPhone = 'address_phone';
  static const String keyAddressLine1 = 'address_line1';
  static const String keyAddressLine2 = 'address_line2';
  static const String keyAddressCity = 'address_city';
  static const String keyAddressState = 'address_state';
  static const String keyAddressZip = 'address_zip';
  static const String keyAddressCountry = 'address_country';

  // Save registration data
  static Future<void> saveUser(
      String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyUserName, name);
    await prefs.setString(keyUserEmail, email);
    await prefs.setString(keyUserPassword, password);
  }

  // Set login state
  static Future<void> setLoggedIn(bool isLoggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIsLoggedIn, isLoggedIn);
  }

  // Get login state
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsLoggedIn) ?? false;
  }

  // Get user data for validation
  static Future<Map<String, String?>> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(keyUserName),
      'email': prefs.getString(keyUserEmail),
      'password': prefs.getString(keyUserPassword),
    };
  }

  // Clear session for logout
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyIsLoggedIn);
  }

  // -----------------------
  // Favorites persistence
  // -----------------------
  static Future<void> saveFavorites(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final stringList = ids.map((e) => e.toString()).toList();
    await prefs.setStringList(keyFavorites, stringList);
  }

  static Future<Set<int>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(keyFavorites) ?? <String>[];
    return list.map((s) => int.tryParse(s)).whereType<int>().toSet();
  }

  // -----------------------
  // Address persistence
  // -----------------------
  static Future<void> saveAddress({
    required String name,
    required String phone,
    required String line1,
    String? line2,
    required String city,
    required String state,
    required String zip,
    required String country,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyAddressName, name);
    await prefs.setString(keyAddressPhone, phone);
    await prefs.setString(keyAddressLine1, line1);
    await prefs.setString(keyAddressLine2, line2 ?? '');
    await prefs.setString(keyAddressCity, city);
    await prefs.setString(keyAddressState, state);
    await prefs.setString(keyAddressZip, zip);
    await prefs.setString(keyAddressCountry, country);
  }

  static Future<Map<String, String?>> loadAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(keyAddressName),
      'phone': prefs.getString(keyAddressPhone),
      'line1': prefs.getString(keyAddressLine1),
      'line2': prefs.getString(keyAddressLine2),
      'city': prefs.getString(keyAddressCity),
      'state': prefs.getString(keyAddressState),
      'zip': prefs.getString(keyAddressZip),
      'country': prefs.getString(keyAddressCountry),
    };
  }

  static Future<bool> hasAddress() async {
    final prefs = await SharedPreferences.getInstance();
    final line1 = prefs.getString(keyAddressLine1);
    final city = prefs.getString(keyAddressCity);
    final country = prefs.getString(keyAddressCountry);
    return (line1 != null && line1.isNotEmpty) &&
        (city != null && city.isNotEmpty) &&
        (country != null && country.isNotEmpty);
  }

  static Future<void> clearAddress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyAddressName);
    await prefs.remove(keyAddressPhone);
    await prefs.remove(keyAddressLine1);
    await prefs.remove(keyAddressLine2);
    await prefs.remove(keyAddressCity);
    await prefs.remove(keyAddressState);
    await prefs.remove(keyAddressZip);
    await prefs.remove(keyAddressCountry);
  }
}
