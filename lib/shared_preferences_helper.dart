// shared_preferences_helper.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SharedPreferencesHelper {
  /// Get the dictionary from SharedPreferences.
  static Future<Map<String, dynamic>> getDictionary(String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(key)) {
      return {};
    }
    String? objjson = prefs.getString(key);
    return jsonDecode(objjson!) as Map<String, dynamic>;
  }

  /// Save the dictionary to SharedPreferences.
  static Future<void> saveDictionary(
    String key,
    Map<String, dynamic> dictionary,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String objjson = jsonEncode(dictionary);
    prefs.setString(key, objjson);
  }

  /// Simple wrapper for storing strings or primitives
  static Future<void> setString(String key, String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }
}
