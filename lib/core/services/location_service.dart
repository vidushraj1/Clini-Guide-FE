/*
import 'package:location/location.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart'; // for kDebugMode

// Simple wrapper for the location package
class LocationService {
  final Location _location = Location();
  LocationData? _lastKnownLocation; // Cache last known location briefly

  Future<LocationData?> getCurrentLocation({bool forceRefresh = false}) async {
    // Return cached location if available and not forcing refresh
    if (!forceRefresh && _lastKnownLocation != null) {
      if (kDebugMode) print("[LocationService] Returning cached location.");
      return _lastKnownLocation;
    }

    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData? locationData;

    if (kDebugMode) print("[LocationService] Checking service and permissions...");

    // Check if location service is enabled
    serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      if (kDebugMode) print("[LocationService] Service disabled, requesting...");
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        if (kDebugMode) print("[LocationService] Service request denied.");
        throw Exception("Location services are disabled. Please enable them in your device settings.");
      }
      if (kDebugMode) print("[LocationService] Service enabled.");
    }

    // Check for location permissions
    permissionGranted = await _location.hasPermission();
    if (kDebugMode) print("[LocationService] Current permission status: $permissionGranted");
    if (permissionGranted == PermissionStatus.denied) {
      if (kDebugMode) print("[LocationService] Permission denied, requesting...");
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        if (kDebugMode) print("[LocationService] Permission request denied.");
        throw Exception("Location permission denied. Please grant permission to find nearby places.");
      }
      if (kDebugMode) print("[LocationService] Permission granted.");
    } else if (permissionGranted == PermissionStatus.deniedForever) {
      if (kDebugMode) print("[LocationService] Permission denied forever.");
      throw Exception("Location permission denied permanently. Please enable it in app settings.");
    }


    // Get location data
    try {
      if (kDebugMode) print("[LocationService] Getting location...");
      // Consider using a specific accuracy and interval if needed continuously
      // await _location.changeSettings(accuracy: LocationAccuracy.balanced, interval: 10000);
      locationData = await _location.getLocation();
      if (locationData.latitude != null && locationData.longitude != null) {
        _lastKnownLocation = locationData; // Cache the new location
        if (kDebugMode) print("[LocationService] Location obtained: ${locationData.latitude}, ${locationData.longitude}");
      } else {
        if (kDebugMode) print("[LocationService] Obtained location data is invalid.");
        throw Exception("Failed to get valid location coordinates.");
      }
      return locationData;
    } on PlatformException catch (e) {
      print("[LocationService] PlatformException: ${e.code} - ${e.message}");
      _lastKnownLocation = null; // Invalidate cache on error
      throw Exception("Failed to get location: ${e.message ?? 'Platform error'}");
    } catch (e) {
      print("[LocationService] Unexpected Error: $e");
      _lastKnownLocation = null; // Invalidate cache on error
      throw Exception("An unexpected error occurred while getting location.");
    }
  }
}*/
