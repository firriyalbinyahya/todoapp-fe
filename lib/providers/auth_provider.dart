import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api.dart';
import '../core/storage.dart';

final authProvider = StateNotifierProvider<AuthProvider, bool>((ref) {
  return AuthProvider();
});

class AuthProvider extends StateNotifier<bool> {
  AuthProvider() : super(false);

  Future<bool> login(String username, String password) async {
    try {
      final response = await Api.post('/login', {
        'username': username,
        'password': password,
      });

      if (response.statusCode == 200) {
        await Storage.saveToken(response.data['token']);
        state = true;
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  Future<bool> register(String username, String password) async {
    try {
      final response = await Api.post('/register', {
        'username': username,
        'password': password,
      });

      if (response.statusCode == 201) {
        return true;
      }
    } catch (e) {
      print("Register Error: $e");
      return false;
    }
    return false;
  }

  Future<void> logout() async {
    await Storage.clearToken();
    state = false;
  }
}
