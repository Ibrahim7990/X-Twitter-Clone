import 'dart:convert';

import 'package:client/core/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class AuthRepository {
  static const String _baseUrl = ApiConstants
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

  Future<UserModel> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: await _headers(withJson: true),
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(jsonDecode(response.body)['message']);
    }

    final data = jsonDecode(response.body);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('token', data['token']);

    return UserModel.fromJson(data['user']);
  }

  Future<UserModel> login({
  required String email,
  required String password,
}) async {
  final response = await http.post(
    Uri.parse('$_baseUrl/login'),
    headers: await _headers(withJson: true),
    body: jsonEncode({
      'email': email,
      'password': password,
    }),
  );

  if (response.statusCode != 200) {
    throw Exception(
      jsonDecode(response.body)['message'],
    );
  }

  final data = jsonDecode(response.body);

  final prefs =
      await SharedPreferences.getInstance();

  await prefs.setString(
    'token',
    data['token'],
  );

  return UserModel.fromJson(
    data['user'],
  );
}

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');

    if (token == null) {
      return null;
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/me'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      await logout();
      return null;
    }

    return UserModel.fromJson(jsonDecode(response.body));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.containsKey('token');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('token');
  }
}
