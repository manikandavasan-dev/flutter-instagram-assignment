import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';

class AuthService {
  final Box usersBox = Hive.box('users');

  String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<bool> registerUser({
    required String mobile,
    required String password,
  }) async {
    if (usersBox.containsKey(mobile)) {
      return false;
    }

    await usersBox.put(mobile, {
      "mobile": mobile,
      "password": hashPassword(password),
    });

    return true;
  }

  bool loginUser({required String mobile, required String password}) {
    final user = usersBox.get(mobile);

    if (user == null) return false;

    if (user["password"] == hashPassword(password)) {
      usersBox.put('currentUser', mobile);
      return true;
    }

    return false;
  }

  String? getCurrentUser() {
    return usersBox.get('currentUser', defaultValue: null);
  }

  void logout() {
    usersBox.delete('currentUser');
  }

  bool isLoggedIn() {
    return usersBox.containsKey('currentUser');
  }

  Map<String, dynamic>? getUserData(String mobile) {
    final user = usersBox.get(mobile);
    if (user == null) return null;
    return Map<String, dynamic>.from(user);
  }

  List<Map<String, dynamic>> getAllUsers() {
    List<Map<String, dynamic>> userList = [];

    for (var key in usersBox.keys) {
      if (key != 'currentUser') {
        final user = usersBox.get(key);
        if (user != null) {
          userList.add(Map<String, dynamic>.from(user));
        }
      }
    }

    return userList;
  }
}
