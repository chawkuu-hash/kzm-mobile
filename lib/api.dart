import 'dart:convert';

import 'package:http/http.dart' as http;

const apiBaseUrl = 'https://fgk.ije.mybluehost.me/website_29befbdc/api';

class Api {
  static Future<http.Response> get(String path, {String? token}) {
    return http.get(
      Uri.parse('$apiBaseUrl/$path'),
      headers: _headers(token),
    );
  }

  static Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) {
    return http.post(
      Uri.parse('$apiBaseUrl/$path'),
      headers: _headers(token),
      body: jsonEncode(body),
    );
  }

  static Map<String, String> _headers(String? token) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
}
