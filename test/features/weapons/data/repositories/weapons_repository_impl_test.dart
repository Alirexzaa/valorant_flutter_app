import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/weapons/data/datasources/weapons_local_data_source.dart';
import 'package:new_block/features/weapons/data/datasources/weapons_remote_data_source.dart';
import 'package:new_block/features/weapons/data/models/weapon_model.dart';
import 'package:new_block/features/weapons/data/repositories/weapons_repository_impl.dart';

class MockWeaponsRemoteDataSource extends Mock
    implements WeaponsRemoteDataSource {}

class MockWeaponsLocalDataSource extends Mock
    implements WeaponsLocalDataSource {}

void main() {
  late MockWeaponsRemoteDataSource mockRemoteDataSource;
  late MockWeaponsLocalDataSource mockLocalDataSource;
  late WeaponsRepositoryImpl repository;

  const tWeapons = [
    WeaponModel(
      id: '1',
      name: 'Vandal',
      category: 'Rifles',
      imageUrl: 'vandal_url',
      skins: [],
    ),
    WeaponModel(
      id: '2',
      name: 'Phantom',
      category: 'Rifles',
      imageUrl: 'phantom_url',
      skins: [],
    ),
  ];

  setUp(() {
    mockRemoteDataSource = MockWeaponsRemoteDataSource();
    mockLocalDataSource = MockWeaponsLocalDataSource();

    repository = WeaponsRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  group('WeaponsRepositoryImpl', () {
    test(
      'should return remote data when the remote call is successful',
      () async {
        when(() => mockRemoteDataSource.getWeapons())
            .thenAnswer((_) async => tWeapons);

        when(() => mockLocalDataSource.cacheWeapons(tWeapons))
            .thenAnswer((_) async {});

        final result = await repository.getWeapons();

        result.fold((failure) => fail('Should return Right (Success)'), (
          weapons,
        ) {
          expect(weapons.length, 2);
          expect(weapons.first.id, '1');
          expect(weapons.first.name, 'Vandal');
        });

        verify(() => mockRemoteDataSource.getWeapons()).called(1);
        verify(() => mockLocalDataSource.cacheWeapons(tWeapons)).called(1);
      },
    );

    test(
      'should return cached data when remote data source throws a Failure',
      () async {
        when(() => mockRemoteDataSource.getWeapons())
            .thenThrow(const NetworkFailure('No Internet'));

        when(() => mockLocalDataSource.getLastWeapons())
            .thenAnswer((_) async => tWeapons);

        final result = await repository.getWeapons();

        result.fold(
          (failure) => fail('Should return Right (Cached Data)'),
          (weapons) => expect(weapons.length, 2),
        );

        verify(() => mockRemoteDataSource.getWeapons()).called(1);
        verify(() => mockLocalDataSource.getLastWeapons()).called(1);
      },
    );

    test(
      'should return Left(CacheFailure) when remote and local both fail',
      () async {
        when(() => mockRemoteDataSource.getWeapons())
            .thenThrow(const NetworkFailure('No Internet'));

        when(() => mockLocalDataSource.getLastWeapons())
            .thenThrow(Exception('No Cache'));

        final result = await repository.getWeapons();

        result.fold(
          (failure) => expect(failure, isA<CacheFailure>()),
          (weapons) => fail('Should return Left (Failure)'),
        );
      },
    );

    test('should return remote data even when caching fails', () async {
      when(() => mockRemoteDataSource.getWeapons())
          .thenAnswer((_) async => tWeapons);

      when(() => mockLocalDataSource.cacheWeapons(tWeapons))
          .thenThrow(Exception('Cache write failed'));

      final result = await repository.getWeapons();

      result.fold((failure) => fail('Should return remote data'), (weapons) {
        expect(weapons.length, 2);
        expect(weapons.first.id, '1');
      });

      verify(() => mockRemoteDataSource.getWeapons()).called(1);
      verify(() => mockLocalDataSource.cacheWeapons(tWeapons)).called(1);

      verifyNever(() => mockLocalDataSource.getLastWeapons());
    });

    test(
      'should propagate unexpected errors without falling back to cache',
      () async {
        when(() => mockRemoteDataSource.getWeapons())
            .thenThrow(FormatException('Invalid weapon data'));

        await expectLater(
          repository.getWeapons(),
          throwsA(isA<FormatException>()),
        );

        verify(() => mockRemoteDataSource.getWeapons()).called(1);
        verifyNever(() => mockLocalDataSource.getLastWeapons());
        verifyNever(() => mockLocalDataSource.cacheWeapons(tWeapons));
      },
    );
  });
}
