import 'package:shared_preferences/shared_preferences.dart';

Future<bool?> getBoolean(String key) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getBool(key); // Returns null if the key doesn't exist
}
