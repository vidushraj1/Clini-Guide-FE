/*
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart'; // for kDebugMode

import '../../../data/models/place_model.dart';

class PlacesListWidget extends StatelessWidget {
  final List<PlaceModel> places;
  final String placeType; // 'pharmacy' or 'hospital'

  const PlacesListWidget({
    super.key,
    required this.places,
    required this.placeType,
  });

  // Attempt to launch Google Maps with search query or lat/lng
  Future<void> _launchMapsUrl(BuildContext context, PlaceModel place) async {
    Uri mapUri;

    // Prioritize using query with name and vicinity for better cross-platform results
    if (place.name.isNotEmpty) {
      final query = Uri.encodeComponent('${place.name}${place.vicinity != null ? ', ${place.vicinity}' : ''}');
      mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query&query_place_id=${place.placeId}'); // Include place ID if available
    }
    // Fallback to lat/lng if name is missing or query fails? (Query is generally better)
    else if (place.latitude != null && place.longitude != null) {
      mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}&query_place_id=${place.placeId}');
    } else {
      if (kDebugMode) print("Cannot launch map: Insufficient place data (name or lat/lng).");
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot open map: Insufficient location data.')));
      return;
    }

    try {
      if (kDebugMode) print("Attempting to launch map URL: $mapUri");
      bool launched = await launchUrl(mapUri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        print('Could not launch $mapUri');
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open default map application.')));
      }
    } catch (e) {
      print('Error launching map URL: $e');
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error opening map: $e')));
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Use a slightly different background to distinguish from AI message bubble
    final backgroundColor = ElevationOverlay.applySurfaceTint(
        theme.colorScheme.surface,
        theme.colorScheme.surfaceTint,
        1 // Low elevation effect
    );


    return Container(
      margin: const EdgeInsets.only(top: 8.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        // Use a subtle border matching the background slightly darker/lighter
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                placeType == 'pharmacy' ? Icons.local_pharmacy : Icons.local_hospital,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Nearby ${placeType == 'pharmacy' ? 'Pharmacies' : 'Hospitals'}:', // Pluralize
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600), // Bold title
              ),
            ],
          ),
          const Divider(height: 16), // Add divider

          if (places.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'No nearby places found matching the criteria.',
                style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
              ),
            )
          else
          // Show top 3-5 results initially
            ...places.take(3).map((place) => _buildPlaceItem(context, place)),

          // Optional: Add a button to view more on map?
          if (places.length > 3)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: TextButton.icon(
                icon: const Icon(Icons.map_outlined, size: 16),
                label: const Text("View more on map"),
                onPressed: () {
                  // Launch a general search query on the map
                  _launchGeneralMapSearch(context, placeType, places.first.latitude, places.first.longitude);
                },
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
              ),
            ),
        ],
      ),
    );
  }

  // Launches a general map search for the place type near the first result's location
  Future<void> _launchGeneralMapSearch(BuildContext context, String placeType, double? lat, double? lon) async {
    String query;
    if (lat != null && lon != null) {
      query = Uri.encodeComponent('nearby $placeType near $lat,$lon');
    } else {
      query = Uri.encodeComponent(placeType); // Fallback to just type search
    }
    final mapUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    try {
      if (await canLaunchUrl(mapUri)) {
        await launchUrl(mapUri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open map application.')));
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error opening map: $e')));
    }
  }


  Widget _buildPlaceItem(BuildContext context, PlaceModel place) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon moved inside the text column for better alignment if needed
          // Icon(placeType == 'pharmacy' ? Icons.local_pharmacy_outlined : Icons.local_hospital_outlined, ... ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600), // Bolder name
                ),
                const SizedBox(height: 2),
                if (place.vicinity != null && place.vicinity!.isNotEmpty)
                  Text(
                    place.vicinity!,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.textTheme.bodySmall?.color?.withOpacity(0.8)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (place.rating != null && place.rating! > 0) ...[
                      Icon(Icons.star_rounded, size: 14, color: Colors.orange.shade700),
                      const SizedBox(width: 3),
                      Text(place.rating!.toStringAsFixed(1), style: theme.textTheme.labelSmall),
                      const SizedBox(width: 10), // More space
                    ],
                    if (place.isOpenNow != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: place.isOpenNow! ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          place.isOpenNow! ? 'Open' : 'Closed',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: place.isOpenNow! ? Colors.green.shade800 : Colors.red.shade800,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Use an outlined button for directions for better visibility
          OutlinedButton(
            onPressed: () => _launchMapsUrl(context, place),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              visualDensity: VisualDensity.compact,
              side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.5)), // Subtle border
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.directions_outlined, color: theme.colorScheme.primary, size: 18),
                const SizedBox(width: 4),
                Text("Map", style: TextStyle(color: theme.colorScheme.primary)),
              ],
            ),
          )
        ],
      ),
    );
  }
}*/
