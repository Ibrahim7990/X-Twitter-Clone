import 'dart:convert';

import 'package:client/core/constants.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tweet_model.dart';


class TweetRepository {
  static const String _baseUrl = ApiConstants.tweets;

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

  Future<List<TweetModel>> getFeed() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/feed'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to like tweet');
    }

    final List data = jsonDecode(response.body);

    return data.map((e) => TweetModel.fromJson(e)).toList();
  }

  Future<TweetModel> getTweet(int tweetId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$tweetId'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to like tweet');
    }

    return TweetModel.fromJson(jsonDecode(response.body));
  }

  Future<TweetModel> createTweet({
    required String content,
    String? image,
  }) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: await _headers(withJson: true),
      body: jsonEncode({'content': content, 'image': image}),
    );

    if (response.statusCode != 201) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to create tweet');
    }

    return TweetModel.fromJson(jsonDecode(response.body));
  }

  Future<TweetModel> replyToTweet({
    required int tweetId,
    required String content,
    String? image,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/$tweetId/reply'),
      headers: await _headers(withJson: true),
      body: jsonEncode({'content': content, 'image': image}),
    );

    if (response.statusCode != 201) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to reply to tweet');
    }

    return TweetModel.fromJson(jsonDecode(response.body));
  }

  Future<void> likeTweet(int tweetId) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/$tweetId/like'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to like tweet');
    }
  }

  Future<void> unlikeTweet(int tweetId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$tweetId/like'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to unlike tweet');
    }
  }

  Future<void> deleteTweet(int tweetId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$tweetId'),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Failed to delete tweet');
    }
  }
}
