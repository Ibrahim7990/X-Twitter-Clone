import 'dart:convert';

import 'package:client/core/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile_model.dart';
import '../models/user_model.dart';

class UserRepository {
  static const String _baseUrl = ApiConstants
      .users; // Replace with your actual base URL for user-related endpoints

  static const String _authUrl = ApiConstants
      .auth; // Replace with your actual base URL for authentication endpoints

  Future<Map<String, String>> _headers({bool withJson = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final headers = <String, String>{};

    if (withJson) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null) {
      headers['x-auth-token'] = token;
    }

    return headers;
  }

  Future<UserModel> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('$_authUrl/me'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to load current user');
    }
    return UserModel.fromJson(jsonDecode(response.body));
  }

  Future<ProfileModel> getProfile(int userId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$userId'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to load profile');
    }

    return ProfileModel.fromJson(jsonDecode(response.body));
  }

  Future<void> followUser(int userId) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/$userId/follow'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to follow user');
    }
  }

  Future<void> unfollowUser(int userId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$userId/follow'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to unfollow user');
    }
  }

  Future<List<UserModel>> getFollowers(int userId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$userId/followers'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to load followers');
    }

    final List data = jsonDecode(response.body);

    return data.map((e) => UserModel.fromJson(e)).toList();
  }

  Future<List<UserModel>> getFollowing(int userId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$userId/following'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to load following');
    }

    final List data = jsonDecode(response.body);

    return data.map((e) => UserModel.fromJson(e)).toList();
  }

  Future<List<UserModel>> searchUsers(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/search/${Uri.encodeComponent(query)}'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);

      throw Exception(body['message'] ?? 'Failed to search users');
    }

    final List data = jsonDecode(response.body);

    return data.map((user) => UserModel.fromJson(user)).toList();
  }
}
