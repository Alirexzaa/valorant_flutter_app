import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/core/network/dio_client.dart';

class FailingHttpClientAdapter implements HttpClientAdapter {
  final DioException error;

  FailingHttpClientAdapter(this.error);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw error;
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('DioClient Interceptors', () {
    late DioClient dioClient;

    Future<void> triggerError(DioException error) async {
      dioClient.dio.httpClientAdapter = FailingHttpClientAdapter(error);

      await dioClient.dio.get('/test');
    }

    setUp(() {
      dioClient = DioClient();
    });

    test('should convert sendTimeout to TimeoutFailure', () async {
      // Arrange
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.sendTimeout,
      );

      // Act
      final call = triggerError(error);

      // Assert
      await expectLater(
        call,
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<TimeoutFailure>(),
          ),
        ),
      );
    });

    test('should convert connectionTimeout to TimeoutFailure', () async {
      // Arrange
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      // Act
      final call = triggerError(error);

      // Assert
      await expectLater(
        call,
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<TimeoutFailure>(),
          ),
        ),
      );
    });

    test('should convert receiveTimeout to TimeoutFailure', () async {
      // Arrange
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.receiveTimeout,
      );

      // Act
      final call = triggerError(error);

      // Assert
      await expectLater(
        call,
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<TimeoutFailure>(),
          ),
        ),
      );
    });

    test('should convert connectionError to NetworkFailure', () async {
      // Arrange
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      // Act
      final call = triggerError(error);

      // Assert
      await expectLater(
        call,
        throwsA(
          isA<DioException>().having(
            (e) => e.error,
            'error',
            isA<NetworkFailure>(),
          ),
        ),
      );
    });

    test('should preserve other Dio exceptions', () async {
      // Arrange
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
      );

      // Act
      final call = triggerError(error);

      // Assert
      await expectLater(
        call,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.badResponse,
          ),
        ),
      );
    });
  });
}
