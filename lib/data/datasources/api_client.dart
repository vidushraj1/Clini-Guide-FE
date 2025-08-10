import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<String?> _getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.tokenKey);
      return token;
    } catch (e) {
      if (kDebugMode) print("[ApiClient] Error reading token from SharedPreferences: $e");
      return null;
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    final headers = {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> _request(
      String method,
      String endpoint, {
        Map<String, dynamic>? body,
        Duration? timeout,
      }) async {
    final headers = await _getHeaders();
    Uri uri;
    try {
      uri = Uri.parse(endpoint);
    } catch (e) {
      print("[ApiClient] FATAL ERROR: Invalid API endpoint URL format: $endpoint");
      throw ArgumentError("Invalid API endpoint URL: $endpoint");
    }

    final requestTimeout = timeout ?? (method.toUpperCase() == 'POST' ? AppConstants.aiTimeout : AppConstants.defaultTimeout);
    final String upperMethod = method.toUpperCase();

    http.Response response;

    try {
      if (kDebugMode) {
        print('[$upperMethod Request]: $endpoint');
        final logHeaders = Map<String, String>.from(headers);
        if (logHeaders.containsKey('Authorization')) {
          logHeaders['Authorization'] = 'Bearer ******';
        }
        print('Headers: $logHeaders');
        if (body != null) {
          final bodyString = jsonEncode(body);
          print('Body: ${bodyString.length > 500 ? '${bodyString.substring(0, 500)}...' : bodyString}');
        }
        print('Timeout: ${requestTimeout.inSeconds}s');
      }

      switch (upperMethod) {
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(requestTimeout);
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(requestTimeout);
          break;
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(requestTimeout);
          break;
        case 'GET':
        default:
          response =
          await _client.get(uri, headers: headers).timeout(requestTimeout);
          break;
      }
      return _handleResponse(response, endpoint, upperMethod);

    } on TimeoutException catch (e) {
      print('[ApiClient] TIMEOUT Error on [$upperMethod] $endpoint after ${requestTimeout.inSeconds}s: ${e.message}');
      throw Exception('Connection timed out. The server took too long to respond (${requestTimeout.inSeconds}s). Please check your connection or try again later.');
    } on SocketException catch (e) {
      print('[ApiClient] SOCKET Error on [$upperMethod] $endpoint: OS Error: ${e.osError?.message} (Code: ${e.osError?.errorCode}), Addr: ${e.address}, Port: ${e.port}');
      throw Exception('Network Error: Could not reach the server ($endpoint). Please check the server address, your internet connection, and firewall settings. (${e.message})');
    } on http.ClientException catch (e) {
      print('[ApiClient] HTTP ClientException on [$upperMethod] $endpoint: ${e.message} (URI: ${e.uri})');
      throw Exception('Network communication error: ${e.message}');
    } catch (e, s) {
      print('[ApiClient] UNEXPECTED Error on [$upperMethod] $endpoint: $e');
      if (kDebugMode) { print('Stack Trace:\n$s'); }
      if (e is Exception) rethrow;
      throw Exception('An unexpected error occurred during the $upperMethod request to $endpoint.');
    }
  }


  Future<dynamic> get(String endpoint, {Duration? timeout}) async {
    return await _request('GET', endpoint, timeout: timeout);
  }

  Future<dynamic> post(String endpoint, {required Map<String, dynamic> body, Duration? timeout}) async {
    return await _request('POST', endpoint, body: body, timeout: timeout /* Using default from _request is fine */);
  }

  Future<dynamic> put(String endpoint, {required Map<String, dynamic> body, Duration? timeout}) async {
    return await _request('PUT', endpoint, body: body, timeout: timeout);
  }

  Future<dynamic> delete(String endpoint, {Duration? timeout}) async {
    return await _request('DELETE', endpoint, timeout: timeout);
  }

  dynamic _handleResponse(http.Response response, String endpoint, String method) {
    dynamic responseBody;
    final statusCode = response.statusCode;

    try {
      if (response.body.isEmpty) {
        if (statusCode >= 200 && statusCode < 300) {
          if (kDebugMode) print('[Response Status]: $statusCode (No Content)');
          return null;
        } else {
          print('[ApiClient] Error: Received empty response body with error status $statusCode on [$method] $endpoint');
          throw Exception('Server returned an empty error response ($statusCode)');
        }
      }
      responseBody = jsonDecode(response.body);
    } catch (e) {
      print('[ApiClient] JSON Decode Error on [$method] $endpoint (Status $statusCode): $e');
      final bodySnippet = response.body.length > 500 ? '${response.body.substring(0, 500)}...' : response.body;
      print('[ApiClient] Raw Response Body Snippet: $bodySnippet');
      throw Exception('Received invalid response format from server (Status $statusCode)');
    }

    if (kDebugMode) {
      print('[Response Status]: $statusCode');
      final bodyString = jsonEncode(responseBody);
      print('[Response Body Snippet]: ${bodyString.length > 500 ? '${bodyString.substring(0, 500)}...' : bodyString}');
    }

    String extractErrorMessage(dynamic body) {
      if (body is Map) {
        return body['message'] as String? ??
            body['error'] as String? ??
            body['detail'] as String? ??
            'Unknown API error structure received.';
      } else if (body is String) {
        return body.length > 150 ? '${body.substring(0,150)}...' : body;
      }
      return 'Unknown or non-standard API error format.';
    }

    if (statusCode >= 200 && statusCode < 300) {
      if (responseBody is Map && responseBody.containsKey('success')) {
        if (responseBody['success'] == true) {
          return responseBody['data'];
        } else {
          final backendMessage = extractErrorMessage(responseBody);
          print("[ApiClient] API Error: Request succeeded (Status $statusCode) but backend indicated failure: $backendMessage");
          throw Exception(backendMessage);
        }
      } else {
        return responseBody;
      }
    } else {
      final errorMessage = extractErrorMessage(responseBody);
      print("[ApiClient] API Error Response on [$method] $endpoint (Status $statusCode): $errorMessage");
      throw Exception('API Error ($statusCode): $errorMessage');
    }
  }
}