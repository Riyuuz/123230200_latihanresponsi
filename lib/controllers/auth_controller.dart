import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';

class AuthController extends GetxController {
  // ── Observables ────────────────────────────────────────────────────────────
  final isLoading = false.obs;
  final isLoggedIn = false.obs;
  final loggedUser = ''.obs;

  // ── Keys SharedPreferences ─────────────────────────────────────────────────
  static const _keyLoggedIn = 'is_logged_in';
  static const _keyLoggedUser = 'logged_user';

  @override
  void onInit() {
    super.onInit();
    _checkSession();
  }

  // ── Session ────────────────────────────────────────────────────────────────
  Future<void> _checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final logged = prefs.getBool(_keyLoggedIn) ?? false;
    if (logged) {
      loggedUser.value = prefs.getString(_keyLoggedUser) ?? '';
      isLoggedIn.value = true;
      Get.offAllNamed('/home');
    } else {
      Get.offAllNamed('/login');
    }
  }

  // ── Register ───────────────────────────────────────────────────────────────
  Future<void> register(String username, String password) async {
    isLoading.value = true;
    final id = await DatabaseService.instance.insertUser(username, password);
    isLoading.value = false;

    if (id != -1) {
      Get.snackbar(
        'Berhasil',
        'Akun berhasil dibuat! Silakan login.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF00C896),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
      Get.offAllNamed('/login');
    } else {
      Get.snackbar(
        'Gagal',
        'Username sudah terdaftar!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4D6D),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.error_outline, color: Colors.white),
      );
    }
  }

  // ── Login ──────────────────────────────────────────────────────────────────
  Future<void> login(String username, String password) async {
    isLoading.value = true;
    final user = await DatabaseService.instance.getUser(username, password);
    isLoading.value = false;

    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString(_keyLoggedUser, username);
      loggedUser.value = username;
      isLoggedIn.value = true;
      Get.offAllNamed('/home');
    } else {
      Get.snackbar(
        'Gagal Login',
        'Username atau password salah!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4D6D),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.error_outline, color: Colors.white),
      );
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    await prefs.remove(_keyLoggedUser);
    loggedUser.value = '';
    isLoggedIn.value = false;
    Get.offAllNamed('/login');
  }
}
