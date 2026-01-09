import 'package:shared_preferences/shared_preferences.dart';

class PremiumService {
  PremiumService._internal();
  static final PremiumService instance = PremiumService._internal();

  static const String _key = 'is_premium_v1';

  Future<bool> isPremium() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  Future<void> setPremium(bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}


