import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

class AuthService {
  static const _keyLoggedIn = 'is_logged_in';
  static const _keyLoggedUser = 'logged_user';

  // ── Register ─────────────────────────────────────────────────────────────
  /// Mendaftarkan user baru ke database SQLite.
  /// Mengembalikan [true] jika berhasil, [false] jika username sudah ada.
  static Future<bool> register(String username, String password) async {
    final id = await DatabaseService.instance.insertUser(username, password);
    return id != -1;
  }

  // ── Login ─────────────────────────────────────────────────────────────────
  /// Memverifikasi username & password terhadap database SQLite.
  /// Menyimpan sesi ke SharedPreferences jika berhasil.
  static Future<bool> login(String username, String password) async {
    final user =
        await DatabaseService.instance.getUser(username, password);

    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString(_keyLoggedUser, username);
      return true;
    }
    return false;
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    await prefs.remove(_keyLoggedUser);
  }

  // ── Session helpers ───────────────────────────────────────────────────────
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  static Future<String?> getLoggedUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLoggedUser);
  }
}
