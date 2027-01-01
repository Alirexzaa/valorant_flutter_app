import 'package:flutter_test/flutter_test.dart';
import 'package:new_block/features/maps/data/models/map_model.dart';
import 'package:new_block/features/maps/domain/entities/map.dart';

void main() {
  group('MapModel', () {
    final map = MapModel(
      id: 'map-uuid-1',
      name: 'Ascent',
      imageUrl: 'https://example.com/ascent.png',
      splashUrl: 'https://example.com/splash.png',
      tacticalMapUrl: 'https://example.com/tactical.png',
      coordinates: 'X: 0, Y: 0',
      callouts: const [
        MapCallout(name: 'A Site'),
        MapCallout(name: 'B Site'),
      ],
    );

    test('should preserve all fields through a JSON round trip', () {
      final json = map.toJson();
      final result = MapModel.fromJson(json);

      expect(result.id, map.id);
      expect(result.name, map.name);
      expect(result.imageUrl, map.imageUrl);
      expect(result.splashUrl, map.splashUrl);
      expect(result.tacticalMapUrl, map.tacticalMapUrl);
      expect(result.coordinates, map.coordinates);
      expect(result.callouts.length, map.callouts.length);
      expect(result.callouts[0].name, 'A Site');
      expect(result.callouts[1].name, 'B Site');
    });

    test('should serialize all map fields into JSON', () {
      final json = map.toJson();

      expect(json['uuid'], 'map-uuid-1');
      expect(json['displayName'], 'Ascent');
      expect(json['listViewIcon'], 'https://example.com/ascent.png');
      expect(json['splash'], 'https://example.com/splash.png');
      expect(json['displayIcon'], 'https://example.com/tactical.png');
      expect(json['coordinates'], 'X: 0, Y: 0');
      expect(json['callouts'], [
        {'regionName': 'A Site'},
        {'regionName': 'B Site'},
      ]);
    });

    test('should handle empty callouts', () {
      final json = map.toJson()..['callouts'] = [];

      final result = MapModel.fromJson(json);

      expect(result.callouts, isEmpty);
    });

    test('should throw when UUID is missing', () {
      final json = Map<String, dynamic>.from(map.toJson())..remove('uuid');

      expect(() => MapModel.fromJson(json), throwsFormatException);
    });

    test('should throw when display name is empty', () {
      final json = Map<String, dynamic>.from(map.toJson())
        ..['displayName'] = '';

      expect(() => MapModel.fromJson(json), throwsFormatException);
    });

    test('should throw when callouts is not a list', () {
      final json = Map<String, dynamic>.from(map.toJson())
        ..['callouts'] = 'invalid';

      expect(() => MapModel.fromJson(json), throwsFormatException);
    });

    test('should throw when a callout has an invalid type', () {
      final json = Map<String, dynamic>.from(map.toJson())
        ..['callouts'] = ['invalid'];

      expect(() => MapModel.fromJson(json), throwsFormatException);
    });

    test('should throw when region name has an invalid type', () {
      final json = Map<String, dynamic>.from(map.toJson())
        ..['callouts'] = [
          {'regionName': 123},
        ];

      expect(() => MapModel.fromJson(json), throwsFormatException);
    });

    test('should allow missing optional fields', () {
      final json = {'uuid': 'map-uuid-2', 'displayName': 'Bind'};

      final result = MapModel.fromJson(json);

      expect(result.id, 'map-uuid-2');
      expect(result.name, 'Bind');
      expect(result.imageUrl, isEmpty);
      expect(result.splashUrl, isEmpty);
      expect(result.tacticalMapUrl, isEmpty);
      expect(result.coordinates, isEmpty);
      expect(result.callouts, isEmpty);
    });
  });
}
