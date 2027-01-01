import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/core/network/dio_client.dart';
import 'package:new_block/features/agents/data/datasources/agents_remote_data_source_impl.dart';

class MockDioClient extends Mock implements DioClient {}

class MockDio extends Mock implements Dio {}

void main() {
  late MockDioClient mockDioClient;
  late MockDio mockDio;
  late LanguageCubit languageCubit;
  late AgentsRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDioClient = MockDioClient();
    mockDio = MockDio();
    languageCubit = LanguageCubit();

    when(() => mockDioClient.dio).thenReturn(mockDio);

    dataSource = AgentsRemoteDataSourceImpl(
      dioClient: mockDioClient,
      languageCubit: languageCubit,
    );
  });

  tearDown(() {
    languageCubit.close();
  });

  final agentJson = {
    'uuid': 'agent-uuid',
    'displayName': 'Jett',
    'description': 'A <b>quick</b> duelist.',
    'displayIcon': 'https://example.com/icon.png',
    'fullPortrait': 'https://example.com/portrait.png',
    'background': 'https://example.com/background.png',
    'backgroundGradientColors': ['ff4655aa', '0f1923ff'],
    'role': {'displayName': 'Duelist'},
    'abilities': [
      {
        'displayName': 'Cloudburst',
        'description': 'Throws a smoke cloud.',
        'displayIcon': 'https://example.com/ability.png',
      },
    ],
  };

  group('getAgents', () {
    test('should return agents when API request succeeds', () async {
      when(
        () => mockDio.get<dynamic>(
          '/agents',
          queryParameters: {'isPlayableCharacter': true, 'language': 'en-US'},
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/agents'),
          data: {
            'data': [agentJson],
          },
        ),
      );

      final result = await dataSource.getAgents();

      expect(result, hasLength(1));
      expect(result.first.id, 'agent-uuid');
      expect(result.first.name, 'Jett');
      expect(result.first.role, 'Duelist');
      expect(result.first.description, 'A quick duelist.');
      expect(result.first.abilities.first.name, 'Cloudburst');

      verify(
        () => mockDio.get<dynamic>(
          '/agents',
          queryParameters: {'isPlayableCharacter': true, 'language': 'en-US'},
        ),
      ).called(1);
    });

    test('should use the currently selected language', () async {
      languageCubit.changeLanguage('de-DE');

      when(
        () => mockDio.get<dynamic>(
          '/agents',
          queryParameters: {'isPlayableCharacter': true, 'language': 'de-DE'},
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/agents'),
          data: {'data': []},
        ),
      );

      await dataSource.getAgents();

      verify(
        () => mockDio.get<dynamic>(
          '/agents',
          queryParameters: {'isPlayableCharacter': true, 'language': 'de-DE'},
        ),
      ).called(1);
    });

    test('should throw ServerFailure when API returns an HTTP error', () async {
      when(
        () => mockDio.get<dynamic>(
          '/agents',
          queryParameters: {'isPlayableCharacter': true, 'language': 'en-US'},
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/agents'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/agents'),
            statusCode: 500,
          ),
        ),
      );

      expect(() => dataSource.getAgents(), throwsA(isA<ServerFailure>()));
    });

    test('should preserve failures created by DioClient', () async {
      const networkFailure = NetworkFailure();

      when(
        () => mockDio.get<dynamic>(
          '/agents',
          queryParameters: {'isPlayableCharacter': true, 'language': 'en-US'},
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/agents'),
          error: networkFailure,
        ),
      );

      expect(() => dataSource.getAgents(), throwsA(same(networkFailure)));
    });

    test(
      'should throw ServerFailure when API response format is invalid',
      () async {
        when(
          () => mockDio.get<dynamic>(
            '/agents',
            queryParameters: {'isPlayableCharacter': true, 'language': 'en-US'},
          ),
        ).thenAnswer(
          (_) async => Response<dynamic>(
            requestOptions: RequestOptions(path: '/agents'),
            data: {'data': 'invalid response'},
          ),
        );

        expect(
          () => dataSource.getAgents(),
          throwsA(
            isA<ServerFailure>().having(
              (failure) => failure.message,
              'message',
              'Invalid agents response format.',
            ),
          ),
        );
      },
    );

    test('should throw ServerFailure when an agent item is not a JSON object', () async {
      when(
        () => mockDio.get<dynamic>(
          '/agents',
          queryParameters: {'isPlayableCharacter': true, 'language': 'en-US'},
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/agents'),
          data: {
            'data': ['invalid agent'],
          },
        ),
      );

      expect(
        () => dataSource.getAgents(),
        throwsA(
          isA<ServerFailure>().having(
            (failure) => failure.message,
            'message',
            'Invalid agents response data: Invalid agent item in API response.',
          ),
        ),
      );
    });

    test(
      'should throw ServerFailure when an agent has missing required fields',
      () async {
        final invalidAgent = Map<String, dynamic>.from(agentJson)
          ..remove('uuid');

        when(
          () => mockDio.get<dynamic>(
            '/agents',
            queryParameters: {'isPlayableCharacter': true, 'language': 'en-US'},
          ),
        ).thenAnswer(
          (_) async => Response<dynamic>(
            requestOptions: RequestOptions(path: '/agents'),
            data: {
              'data': [invalidAgent],
            },
          ),
        );

        expect(
          () => dataSource.getAgents(),
          throwsA(
            isA<ServerFailure>().having(
              (failure) => failure.message,
              'message',
              'Invalid agents response data: Invalid or missing "uuid" in agent data.',
            ),
          ),
        );
      },
    );
  });
}
