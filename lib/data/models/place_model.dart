/*
import 'package:equatable/equatable.dart';

class PlaceModel extends Equatable {
  final String placeId;
  final String name;
  final String? vicinity;
  final double? latitude;
  final double? longitude;
  final double? rating;
  final bool? isOpenNow;

  const PlaceModel({
    required this.placeId,
    required this.name,
    this.vicinity,
    this.latitude,
    this.longitude,
    this.rating,
    this.isOpenNow,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final geometry = json['geometry'] as Map<String, dynamic>?;
    final location = geometry?['location'] as Map<String, dynamic>?;
    final openingHours = json['opening_hours'] as Map<String, dynamic>?;

    return PlaceModel(
      placeId: json['place_id'] as String? ?? 'N/A_${DateTime.now().millisecondsSinceEpoch}',
      name: json['name'] as String? ?? 'Unknown Place',
      vicinity: json['vicinity'] as String?,
      latitude: (location?['lat'] as num?)?.toDouble(),
      longitude: (location?['lng'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble(),
      isOpenNow: openingHours?['open_now'] as bool?,
    );
  }

  @override
  List<Object?> get props => [placeId, name, vicinity, latitude, longitude, rating, isOpenNow];
}*/
