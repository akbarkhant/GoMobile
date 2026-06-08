import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  // Points to your Node.js backend API gateway
  final String _baseUrl = 'http://localhost:5000/api'; // Dropped /auth here so it can routing cleanly to both modules
  final _storage = const FlutterSecureStorage();

  // Handles User Sign Up
  Future<Map<String, dynamic>> signup(String username, String email, String password) async {
    final url = Uri.parse('$_baseUrl/auth/signup');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'email': email, 'password': password}),
      );
      return jsonDecode(response.body);
    } catch (error) {
      return {'success': false, 'error': 'Cannot reach the backend server.'};
    }
  }

  // Handles User Login & Saves the JWT Token securely on the device
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/auth/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        await _storage.write(key: 'jwt_token', value: responseData['token']);
      }
      return responseData;
    } catch (error) {
      return {'success': false, 'error': 'Cannot reach the backend server.'};
    }
  }

  // Fetch Channels directly from your PostgreSQL channels database table
  Future<List<dynamic>> fetchChannels() async {
    final url = Uri.parse('$_baseUrl/channels'); 

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        throw Exception('Failed to pull core database sync channels');
      }
    } catch (e) {
      print('Network Exception: $e'); 
      return []; // Return clean empty state if connection drops
    }
  }

  Future<Map<String, dynamic>> signUp(String email, String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'username': username,
          'password': password,
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'data': responseData};
      } else {
        return {
          'success': false,
          'error': responseData['error'] ?? 'Registration transaction rejected.'
        };
      }
    } catch (e) {
      debugPrint('Auth Exception inside signUp: $e');
      return {'success': false, 'error': 'Cannot establish network link to identity engine.'};
    }
  }
}
