// session_manager.dart

import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static final SessionManager _instance = SessionManager._internal();

  factory SessionManager() => _instance;

  SessionManager._internal();

  int? userId;
  String? username;
  bool isAdmin = false;

  Future<void> saveSession(int id, String username, bool isAdmin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', id);
    await prefs.setString('username', username);
    await prefs.setBool('isAdmin', isAdmin);
    this.userId = id;
    this.username = username;
    this.isAdmin = isAdmin;
  }

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getInt('userId');
    username = prefs.getString('username');
    isAdmin = prefs.getBool('isAdmin') ?? false;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    userId = null;
    username = null;
    isAdmin = false;
  }
}
