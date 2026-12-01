import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Сохранение пользователя при регистрации
  static Future<void> saveUser(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    await prefs.setString('user_password', password);
  }

  // Проверка при входе
  static Future<bool> checkLogin(
    String email,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('user_email');
    final savedPassword = prefs.getString('user_password');

    return email == savedEmail && password == savedPassword;
  }

  // Получение почты для профиля
  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_email');
  }
}
