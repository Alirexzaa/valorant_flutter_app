import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/core/network/dio_client.dart';
import 'package:new_block/features/weapons/data/datasources/weapons_remote_data_source_impl.dart';

class MockDioClient extends Mock implements DioClient {}

class MockDio extends Mock implements Dio {}

void main() {
  late MockDioClient mockDioClient;
  late MockDio mockDio;
  late LanguageCubit languageCubit;
  late WeaponsRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDioClient = MockDioClient();
    mockDio = MockDio();
    languageCubit = LanguageCubit();

    when(() => mockDioClient.dio).thenReturn(mockDio);

    dataSource = WeaponsRemoteDataSourceImpl(
      dioClient: mockDioClient,
      languageCubit: languageCubit,
    );
  });

  tearDown(() {
    languageCubit.close();
  });

  final weaponJson = {
    'uuid': 'weapon-uuid',
    'displayName': 'Vandal',
    'category': 'EEquippableCategory::Rifle',
    'displayIcon': 'https://example.com/vandal.png',
    'skins': [
      {
        'displayName': 'Prime Vandal',
        'displayIcon': 'https://example.com/prime.png',
        'chromas': [
          {'streamedVideo': 'https://example.com/prime-video.mp4'},
        ],
      },
    ],
    'weaponStats': {
      'fireRate': 9.75,
      'magazineSize': 25,
      'reloadTimeSeconds': 2.5,
      'equipTimeSeconds': 0.75,
      'runSpeedMultiplier': 0.76,
    },
  };

  group('getWeapons', () {
    test('should return weapons when API request succeeds', () async {
      when(
        () => mockDio.get<dynamic>(
          '/weapons',
          queryParameters: {'language': 'en-US'},
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/weapons'),
          data: {
            'data': [weaponJson],
          },
        ),
      );

      final result = await dataSource.getWeapons();

      expect(result, hasLength(1));
      expect(result.first.id, 'weapon-uuid');
      expect(result.first.name, 'Vandal');
      expect(result.first.category, 'Rifle');
      expect(result.first.skins.first.name, 'Prime Vandal');
      expect(
        result.first.skins.first.videoUrl,
        'https://example.com/prime-video.mp4',
      );
      expect(result.first.stats?.fireRate, 9.75);
      expect(result.first.stats?.magazineSize, 25);

      verify(
        () => mockDio.get<dynamic>(
          '/weapons',
          queryParameters: {'language': 'en-US'},
        ),
      ).called(1);
    });

    test('should use the currently selected language', () async {
      languageCubit.changeLanguage('de-DE');

      when(
        () => mockDio.get<dynamic>(
          '/weapons',
          queryParameters: {'language': 'de-DE'},
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/weapons'),
          data: {'data': []},
        ),
      );

      await dataSource.getWeapons();

      verify(
        () => mockDio.get<dynamic>(
          '/weapons',
          queryParameters: {'language': 'de-DE'},
        ),
      ).called(1);
    });

    test('should throw ServerFailure when API returns an HTTP error', () async {
      when(
        () => mockDio.get<dynamic>(
          '/weapons',
          queryParameters: {'language': 'en-US'},
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/weapons'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/weapons'),
            statusCode: 500,
          ),
        ),
      );

      expect(() => dataSource.getWeapons(), throwsA(isA<ServerFailure>()));
    });

    test('should preserve failures created by DioClient', () async {
      const networkFailure = NetworkFailure();

      when(
        () => mockDio.get<dynamic>(
          '/weapons',
          queryParameters: {'language': 'en-US'},
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/weapons'),
          error: networkFailure,
        ),
      );

      expect(() => dataSource.getWeapons(), throwsA(same(networkFailure)));
    });

    test(
      'should throw ServerFailure when API response format is invalid',
      () async {
        when(
          () => mockDio.get<dynamic>(
            '/weapons',
            queryParameters: {'language': 'en-US'},
          ),
        ).thenAnswer(
          (_) async => Response<dynamic>(
            requestOptions: RequestOptions(path: '/weapons'),
            data: {'data': 'invalid response'},
          ),
        );

        expect(
          () => dataSource.getWeapons(),
          throwsA(
            isA<ServerFailure>().having(
              (failure) => failure.message,
              'message',
              'Invalid weapons response format.',
            ),
          ),
        );
      },
    );

    test(
      'should throw ServerFailure when a weapon item is not a JSON object',
      () async {
        when(
          () => mockDio.get<dynamic>(
            '/weapons',
            queryParameters: {'language': 'en-US'},
          ),
        ).thenAnswer(
          (_) async => Response<dynamic>(
            requestOptions: RequestOptions(path: '/weapons'),
            data: {
              'data': ['invalid weapon'],
            },
          ),
        );

        expect(
          () => dataSource.getWeapons(),
          throwsA(
            isA<ServerFailure>().having(
              (failure) => failure.message,
              'message',
              'Invalid weapons response data: Invalid weapon item in API response.',
            ),
          ),
        );
      },
    );

    test(
      'should throw ServerFailure when a weapon has missing required fields',
      () async {
        final invalidWeapon = Map<String, dynamic>.from(weaponJson)
          ..remove('uuid');

        when(
          () => mockDio.get<dynamic>(
            '/weapons',
            queryParameters: {'language': 'en-US'},
          ),
        ).thenAnswer(
          (_) async => Response<dynamic>(
            requestOptions: RequestOptions(path: '/weapons'),
            data: {
              'data': [invalidWeapon],
            },
          ),
        );

        expect(
          () => dataSource.getWeapons(),
          throwsA(
            isA<ServerFailure>().having(
              (failure) => failure.message,
              'message',
              'Invalid weapons response data: Invalid or missing "uuid" in weapon data.',
            ),
          ),
        );
      },
    );
  });
}
