import 'package:new_block/features/maps/domain/entities/map.dart';

class MapModel extends ValorantMap {
  const MapModel({
    required super.id,
    required super.name,
    required super.imageUrl,
    required super.splashUrl,
    required super.tacticalMapUrl,
    required super.coordinates,
    required super.callouts,
  });

  factory MapModel.fromJson(Map<String, dynamic> json) {
    String requiredString(Map<String, dynamic> data, String key) {
      final value = data[key];

      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Invalid or missing "$key" in map data.');
      }

      return value;
    }

    String optionalString(Map<String, dynamic> data, String key) {
      final value = data[key];

      if (value == null) return '';

      if (value is! String) {
        throw FormatException('Invalid "$key" in map data.');
      }

      return value;
    }

    // Parse map callouts.
    final calloutsJson = json['callouts'];
    final List<MapCallout> calloutsList = [];

    if (calloutsJson != null) {
      if (calloutsJson is! List) {
        throw const FormatException('Invalid "callouts" in map data.');
      }

      for (final callout in calloutsJson) {
        if (callout is! Map<String, dynamic>) {
          throw const FormatException('Invalid callout in map data.');
        }

        final regionName = optionalString(callout, 'regionName');

        calloutsList.add(MapCallout(name: regionName));
      }
    }

    return MapModel(
      id: requiredString(json, 'uuid'),
      name: requiredString(json, 'displayName'),
      imageUrl: optionalString(json, 'listViewIcon'),
      splashUrl: optionalString(json, 'splash'),
      tacticalMapUrl: optionalString(json, 'displayIcon'),
      coordinates: optionalString(json, 'coordinates'),
      callouts: calloutsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': id,
      'displayName': name,
      'listViewIcon': imageUrl,
      'splash': splashUrl,
      'displayIcon': tacticalMapUrl,
      'coordinates': coordinates,
      'callouts': callouts
          .map((callout) => {'regionName': callout.name})
          .toList(),
    };
  }
}
