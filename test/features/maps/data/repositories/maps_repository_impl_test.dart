import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';

import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/maps/data/datasources/maps_local_data_source.dart';
import 'package:new_block/features/maps/data/datasources/maps_remote_data_source.dart';
import 'package:new_block/features/maps/data/models/map_model.dart';
import 'package:new_block/features/maps/data/repositories/maps_repository_impl.dart';
import 'package:new_block/features/maps/domain/entities/map.dart';

class MockMapsRemoteDataSource extends Mock implements MapsRemoteDataSource {}

class MockMapsLocalDataSource extends Mock implements MapsLocalDataSource {}

void main() {
  late MockMapsRemoteDataSource mockRemoteDataSource;
  late MockMapsLocalDataSource mockLocalDataSource;
  late MapsRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockMapsRemoteDataSource();
    mockLocalDataSource = MockMapsLocalDataSource();

    repository = MapsRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  final maps = [
    const MapModel(
      id: 'map-1',
      name: 'Ascent',
      imageUrl: 'https://example.com/ascent.png',
      splashUrl: 'https://example.com/splash.png',
      tacticalMapUrl: 'https://example.com/tactical.png',
      coordinates: 'X: 0, Y: 0',
      callouts: [],
    ),
  ];

  group('getMaps', () {
    test('should return remote maps when remote request succeeds', () async {
      when(() => mockRemoteDataSource.getMaps()).thenAnswer((_) async => maps);

      when(() => mockLocalDataSource.cacheMaps(maps)).thenAnswer((_) async {});

      final result = await repository.getMaps();

      expect(result, Right<Failure, List<ValorantMap>>(maps));

      verify(() => mockRemoteDataSource.getMaps()).called(1);
      verify(() => mockLocalDataSource.cacheMaps(maps)).called(1);
      verifyNever(() => mockLocalDataSource.getLastMaps());
    });

    test('should return remote maps when cache write fails', () async {
      when(() => mockRemoteDataSource.getMaps()).thenAnswer((_) async => maps);

      when(() => mockLocalDataSource.cacheMaps(maps))
          .thenThrow(Exception('Cache write failed'));

      final result = await repository.getMaps();

      expect(result, Right<Failure, List<ValorantMap>>(maps));

      verify(() => mockRemoteDataSource.getMaps()).called(1);
      verify(() => mockLocalDataSource.cacheMaps(maps)).called(1);
      verifyNever(() => mockLocalDataSource.getLastMaps());
    });

    test('should return cached maps when remote request fails', () async {
      when(() => mockRemoteDataSource.getMaps())
          .thenThrow(NetworkFailure('No internet connection'));

      when(() => mockLocalDataSource.getLastMaps())
          .thenAnswer((_) async => maps);

      final result = await repository.getMaps();

      expect(result, Right<Failure, List<ValorantMap>>(maps));

      verify(() => mockRemoteDataSource.getMaps()).called(1);
      verify(() => mockLocalDataSource.getLastMaps()).called(1);
      verifyNever(() => mockLocalDataSource.cacheMaps(any()));
    });

    test(
      'should return CacheFailure when remote and cache both fail',
      () async {
        when(() => mockRemoteDataSource.getMaps())
            .thenThrow(NetworkFailure('No internet connection'));

        when(() => mockLocalDataSource.getLastMaps())
            .thenThrow(Exception('Cache read failed'));

        final result = await repository.getMaps();

        expect(result, isA<Left<Failure, List<ValorantMap>>>());

        result.match(
          (failure) => expect(failure, isA<CacheFailure>()),
          (_) => fail('Expected CacheFailure'),
        );
      },
    );

    test('should propagate unexpected remote errors', () async {
      when(() => mockRemoteDataSource.getMaps())
          .thenThrow(FormatException('Invalid map data'));

      expect(() => repository.getMaps(), throwsA(isA<FormatException>()));

      verifyNever(() => mockLocalDataSource.getLastMaps());
    });
  });
}
