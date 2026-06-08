import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ChannelService {
  // Central API gateway endpoint pointing to your Node.js backend
  static const String _baseUrl = 'http://localhost:5000/api/channels';

  Future<List<dynamic>> fetchChannels() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        // Direct serialization from response body to Dart Iterable list
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        throw Exception('Failed to pull core database sync channels');
      }
    } catch (e) {
      // Lint-compliant diagnostic tracking
      debugPrint('Network Exception inside fetchChannels: $e');
      return []; // Graceful empty state rollback on network failure
    }
  }


  Future<Map<String, dynamic>> createChannel(String name, String description) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'description': description,
        }),
      );

      final responseData = jsonDecode(response.body);

      // Node.js controller sends { success: true, channel: {...} } or { success: false, error: "..." }
      if (response.statusCode == 201 || response.statusCode == 200) {
        return responseData is Map<String, dynamic> 
            ? responseData 
            : {'success': true};
      } else {
        return {
          'success': false,
          'error': responseData['error'] ?? 'Pipeline rejected configuration data.'
        };
      }
    } catch (e) {
      debugPrint('Network Exception inside createChannel: $e');
      return {
        'success': false, 
        'error': 'Cannot communicate with the core communication engine.'
      };
    }
  }
}