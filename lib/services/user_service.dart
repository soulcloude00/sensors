import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class UserService {
  static const String _usersKey = 'authorized_users';

  Future<List<User>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList(_usersKey) ?? [];
    return usersJson.map((json) => User.fromJson(jsonDecode(json))).toList();
  }

  Future<List<User>> getUsersByAuthType(AuthType authType) async {
    final allUsers = await getUsers();
    return allUsers.where((user) => user.authType == authType).toList();
  }

  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getUsers();

    // Remove existing user with same ID if exists
    users.removeWhere((u) => u.id == user.id);

    // Add new user
    users.add(user);

    final usersJson = users.map((u) => jsonEncode(u.toJson())).toList();
    await prefs.setStringList(_usersKey, usersJson);
  }

  Future<void> deleteUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getUsers();
    users.removeWhere((u) => u.id == userId);

    final usersJson = users.map((u) => jsonEncode(u.toJson())).toList();
    await prefs.setStringList(_usersKey, usersJson);
  }

  Future<User?> findUserByFaceEmbedding(List<double> embedding, double threshold) async {
    final faceUsers = await getUsersByAuthType(AuthType.face);

    for (final user in faceUsers) {
      if (user.faceEmbedding != null) {
        final distance = _calculateEuclideanDistance(embedding, user.faceEmbedding!);
        if (distance < threshold) {
          return user;
        }
      }
    }
    return null;
  }

  double _calculateEuclideanDistance(List<double> a, List<double> b) {
    if (a.length != b.length) return double.infinity;

    double sum = 0;
    for (int i = 0; i < a.length; i++) {
      final diff = a[i] - b[i];
      sum += diff * diff;
    }
    return sum; // Note: This is squared distance, but works for comparison
  }

  Future<bool> hasUsers() async {
    final users = await getUsers();
    return users.isNotEmpty;
  }

  Future<bool> hasUsersForAuthType(AuthType authType) async {
    final users = await getUsersByAuthType(authType);
    return users.isNotEmpty;
  }
}
