import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/core/network/dio_client.dart';
import 'package:new_block/features/maps/data/datasources/maps_remote_data_source_impl.dart';

class MockDioClient extends Mock implements DioClient {}

class MockDio extends Mock implements Dio {}

void main() {
  late MockDioClient mockDioClient;
  late MockDio mockDio;
  late LanguageCubit languageCubit;
  late MapsRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDioClient = MockDioClient();
    mockDio = MockDio();
    languageCubit = LanguageCubit();

    when(() => mockDioClient.dio).thenReturn(mockDio);

    dataSource = MapsRemoteDataSourceImpl(
      dioClient: mockDioClient,
      languageCubit: languageCubit,
    );
  });

  tearDown(() {
    languageCubit.close();
  });

  group('getMaps', () {
    final responseData = {
      'data': [
        {
          'uuid': 'map-uuid-1',
          'displayName': 'Ascent',
          'listViewIcon': 'https://example.com/ascent.png',
          'splash': 'https://example.com/ascent-splash.png',
          'displayIcon': 'https://example.com/ascent-map.png',
          'coordinates': 'X: 0, Y: 0',
          'callouts': [
            {'regionName': 'A Site'},
            {'regionName': 'B Site'},
          ],
        },
      ],
    };

    test('should return maps when API call is successful', () async {
      when(
        () => mockDio.get(
          '/maps',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/maps'),
          data: responseData,
        ),
      );

      final result = await dataSource.getMaps();

      expect(result, hasLength(1));
      expect(result.first.id, 'map-uuid-1');
      expect(result.first.name, 'Ascent');
      expect(result.first.callouts, hasLength(2));

      verify(
        () => mockDio.get(
          '/maps',
          queryParameters: {'language': languageCubit.state},
        ),
      ).called(1);
    });

    test('should pass the selected language to API', () async {
      languageCubit.changeLanguage('de-DE');

      when(
        () => mockDio.get(
          '/maps',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/maps'),
          data: responseData,
        ),
      );

      await dataSource.getMaps();

      verify(() => mockDio.get('/maps', queryParameters: {'language': 'de-DE'}))
          .called(1);
    });

    test('should throw ServerFailure when HTTP response fails', () async {
      when(
        () => mockDio.get(
          '/maps',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/maps'),
          response: Response(
            requestOptions: RequestOptions(path: '/maps'),
            statusCode: 500,
          ),
        ),
      );

      expect(
        () => dataSource.getMaps(),
        throwsA(
          isA<ServerFailure>().having(
            (failure) => failure.message,
            'message',
            'Failed to load maps (HTTP 500).',
          ),
        ),
      );
    });

    test('should preserve NetworkFailure from DioClient', () async {
      final failure = NetworkFailure('No internet connection');

      when(
        () => mockDio.get(
          '/maps',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/maps'),
          error: failure,
        ),
      );

      expect(() => dataSource.getMaps(), throwsA(same(failure)));
    });

    test(
      'should throw ServerFailure when response format is invalid',
      () async {
        when(
          () => mockDio.get(
            '/maps',
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/maps'),
            data: {'data': 'invalid'},
          ),
        );

        expect(
          () => dataSource.getMaps(),
          throwsA(
            isA<ServerFailure>().having(
              (failure) => failure.message,
              'message',
              'Invalid maps response format.',
            ),
          ),
        );
      },
    );

    test(
      'should throw ServerFailure when a map item is not a JSON object',
      () async {
        when(
          () => mockDio.get(
            '/maps',
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/maps'),
            data: {
              'data': ['invalid map'],
            },
          ),
        );

        expect(
          () => dataSource.getMaps(),
          throwsA(
            isA<ServerFailure>().having(
              (failure) => failure.message,
              'message',
              'Invalid maps response data: Invalid map item in API response.',
            ),
          ),
        );
      },
    );

    test(
      'should throw ServerFailure when a map has missing required fields',
      () async {
        final invalidMap = Map<String, dynamic>.from(
          responseData['data']!.first as Map<String, dynamic>,
        )..remove('uuid');

        when(
          () => mockDio.get(
            '/maps',
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/maps'),
            data: {
              'data': [invalidMap],
            },
          ),
        );

        expect(
          () => dataSource.getMaps(),
          throwsA(
            isA<ServerFailure>().having(
              (failure) => failure.message,
              'message',
              'Invalid maps response data: Invalid or missing "uuid" in map data.',
            ),
          ),
        );
      },
    );
  });
}
