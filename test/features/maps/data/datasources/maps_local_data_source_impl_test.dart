import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:new_block/features/maps/data/datasources/maps_local_data_source_impl.dart';
import 'package:new_block/features/maps/data/models/map_model.dart';
import 'package:new_block/features/maps/domain/entities/map.dart';

class MockSharedPreferences extends Mock implements SharedPreferences {}

void main() {
  late MockSharedPreferences mockSharedPreferences;
  late MapsLocalDataSourceImpl dataSource;

  const cachedMapsKey = 'CACHED_MAPS';

  final maps = [
    const MapModel(
      id: 'map-uuid-1',
      name: 'Ascent',
      imageUrl: 'https://example.com/ascent.png',
      splashUrl: 'https://example.com/splash.png',
      tacticalMapUrl: 'https://example.com/tactical.png',
      coordinates: 'X: 0, Y: 0',
      callouts: [
        MapCallout(name: 'A Site'),
        MapCallout(name: 'B Site'),
      ],
    ),
  ];

  setUp(() {
    mockSharedPreferences = MockSharedPreferences();

    dataSource = MapsLocalDataSourceImpl(
      sharedPreferences: mockSharedPreferences,
    );
  });

  group('cacheMaps', () {
    test('should cache and retrieve complete map data', () async {
      String? cachedJson;

      when(() => mockSharedPreferences.setString(cachedMapsKey, any()))
          .thenAnswer((invocation) async {
            cachedJson = invocation.positionalArguments[1] as String;
            return true;
          });

      when(() => mockSharedPreferences.getString(cachedMapsKey))
          .thenAnswer((_) => cachedJson);

      await dataSource.cacheMaps(maps);

      final result = await dataSource.getLastMaps();

      expect(result, hasLength(1));
      expect(result.first.id, maps.first.id);
      expect(result.first.name, maps.first.name);
      expect(result.first.imageUrl, maps.first.imageUrl);
      expect(result.first.splashUrl, maps.first.splashUrl);
      expect(result.first.tacticalMapUrl, maps.first.tacticalMapUrl);
      expect(result.first.coordinates, maps.first.coordinates);
      expect(result.first.callouts, hasLength(2));
      expect(result.first.callouts[0].name, 'A Site');
      expect(result.first.callouts[1].name, 'B Site');
    });

    test('should throw when no cached data exists', () async {
      when(() => mockSharedPreferences.getString(cachedMapsKey))
          .thenReturn(null);

      expect(() => dataSource.getLastMaps(), throwsA(isA<Exception>()));
    });

    test('should store maps as valid JSON', () async {
      String? cachedJson;

      when(() => mockSharedPreferences.setString(cachedMapsKey, any()))
          .thenAnswer((invocation) async {
            cachedJson = invocation.positionalArguments[1] as String;
            return true;
          });

      await dataSource.cacheMaps(maps);

      final decodedJson = json.decode(cachedJson!) as List;

      expect(decodedJson, hasLength(1));
      expect(decodedJson.first['uuid'], 'map-uuid-1');
      expect(decodedJson.first['displayName'], 'Ascent');
      expect(decodedJson.first['callouts'], hasLength(2));
    });
  });
}
