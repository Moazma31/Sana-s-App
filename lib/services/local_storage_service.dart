import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static get SharedPreferences => null;


  static Future<void> saveUserData({
    required String name,
    required String email,
    required String phone,
    required String city,
    required String bloodGroup,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('name', name);
    await prefs.setString('email', email);
    await prefs.setString('phone', phone);
    await prefs.setString('city', city);
    await prefs.setString('bloodGroup', bloodGroup);
  }

  static Future<Map<String, String>> getUserData({
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'name': prefs.getString('name') ?? '',
      'email': prefs.getString('email') ?? '',
      'phone': prefs.getString('phone') ?? '',
      'city': prefs.getString('city') ?? '',
      'bloodGroup': prefs.getString('bloodGroup') ?? '',
    };
  }

  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('name');
    await prefs.remove('email');
    await prefs.remove('phone');
    await prefs.remove('city');
    await prefs.remove('bloodGroup');
  }
}