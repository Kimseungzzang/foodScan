import 'package:shared_preferences/shared_preferences.dart';

class ConsentRepository {
  static const String _answeredKey = 'ads_consent_answered';
  static const String _grantedKey = 'ads_consent_granted';

  Future<bool?> readAdsConsent() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool answered = prefs.getBool(_answeredKey) ?? false;
    if (!answered) {
      return null;
    }
    return prefs.getBool(_grantedKey) ?? false;
  }

  Future<void> saveAdsConsent(bool granted) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_answeredKey, true);
    await prefs.setBool(_grantedKey, granted);
  }
}
