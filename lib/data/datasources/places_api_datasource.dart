/*
import 'dart:convert';
import 'dart:async';
import 'dart:io'; // <-- ADDED IMPORT FOR SocketException
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../models/place_model.dart';

class PlacesApiDataSource {
  final http.Client _client;

  // Allow injecting http client for testing
  PlacesApiDataSource({http.Client? client}) : _client = client ?? http.Client();

  /// Finds nearby places using Google Places API.
  /// Returns a list of PlaceModel. Throws Exception on error.
  Future<List<PlaceModel>> findNearbyPlaces({
    required double latitude,
    required double longitude,
    required String placeType, // 'pharmacy' or 'hospital'
    double radius = AppConstants.nearbyRadiusMeters,
    String apiKey = AppConstants.googleMapsApiKey,
  }) async {
    // Construct the URL
    final queryParams = {
      'location': '$latitude,$longitude',
      'radius': radius.toString(),
      'type': placeType,
      'key': apiKey,
    };
    final url = Uri.https('maps.googleapis.com', '/maps/api/place/nearbysearch/json', queryParams);


    if (apiKey == "YOUR_GOOGLE_MAPS_API_KEY_HERE" || apiKey.isEmpty) {
      print("[PlacesApiDataSource] ERROR: Google Maps API Key is missing or not replaced in app_constants.dart!");
      throw Exception("API Key Error: Google Maps API Key is not configured.");
    }

    try {
      if (kDebugMode) print('[Places API Request]: ${Uri.decodeFull(url.toString()).replaceFirst(apiKey, 'YOUR_API_KEY')}'); // Hide key

      final response = await _client.get(url).timeout(AppConstants.defaultTimeout);

      if (kDebugMode) print('[Places API Response Status]: ${response.statusCode}');

      if (response.statusCode == 200) {
        final decodedResponse = jsonDecode(response.body) as Map<String, dynamic>;
        final status = decodedResponse['status'] as String?;

        if (kDebugMode) print('[Places API Response Status Field]: $status');

        switch (status) {
          case 'OK':
            final results = decodedResponse['results'] as List<dynamic>? ?? [];
            final places = results
                .map((placeJson) => PlaceModel.fromJson(placeJson as Map<String, dynamic>))
                .toList();
            if (kDebugMode) print('[Places API] Found ${places.length} results.');
            return places;
          case 'ZERO_RESULTS':
            if (kDebugMode) print('[Places API] Zero results found.');
            return []; // No places found is valid
          case 'OVER_QUERY_LIMIT':
            print("[Places API Error] Status: $status. You have exceeded your quota.");
            throw Exception('Places API Error: Quota exceeded.');
          case 'REQUEST_DENIED':
            print("[Places API Error] Status: $status. Request denied. Check API Key and permissions. Message: ${decodedResponse['error_message']} ");
            throw Exception('Places API Error: Request Denied. ${decodedResponse['error_message']}');
          case 'INVALID_REQUEST':
            print("[Places API Error] Status: $status. Invalid request. Message: ${decodedResponse['error_message']}");
            throw Exception('Places API Error: Invalid Request. ${decodedResponse['error_message']}');
          default: // Includes UNKNOWN_ERROR
            print("[Places API Error] Status: $status. Unknown error. Body: ${response.body}");
            throw Exception('Google Places API Error: $status');
        }
      } else {
        // Handle non-200 HTTP status codes
        print("[Places API HTTP Error] Status: ${response.statusCode}, Body: ${response.body}");
        throw Exception('Failed to fetch nearby places (HTTP ${response.statusCode})');
      }
    } on TimeoutException {
      throw Exception('Request to Google Places API timed out (${AppConstants.defaultTimeout.inSeconds}s).');
    } on SocketException catch(e) { // Now Dart knows what SocketException is
      throw Exception('Network error connecting to Google Places API: ${e.message}');
    } on http.ClientException catch (e) {
      throw Exception('Network error (Client): ${e.message}');
    } catch (e) {
      print("[PlacesApiDataSource] Unexpected Error fetching nearby places: $e");
      if (e is Exception) rethrow; // Rethrow known exceptions
      throw Exception('An unexpected error occurred while finding nearby places.');
    }
  }
}*/
