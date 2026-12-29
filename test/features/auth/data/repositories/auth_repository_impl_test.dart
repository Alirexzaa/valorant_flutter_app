import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:new_block/features/auth/domain/entities/app_user.dart';

import '../mocks/auth_remote_data_source_mock.dart';

class MockFirebaseUser extends Mock implements User {}

void main() {
  late AuthRemoteDataSourceMock remoteDataSource;
  late AuthRepositoryImpl repository;
  late MockFirebaseUser firebaseUser;

  setUp(() {
    remoteDataSource = AuthRemoteDataSourceMock();
    repository = AuthRepositoryImpl(remoteDataSource: remoteDataSource);
    firebaseUser = MockFirebaseUser();
  });

  group('AuthRepositoryImpl', () {
    group('authStateChanges', () {
      test('should emit AppUser when Firebase user is authenticated', () async {
        when(() => firebaseUser.uid).thenReturn('test-uid');
        when(() => firebaseUser.email).thenReturn('test@example.com');

        when(() => remoteDataSource.authStateChanges())
            .thenAnswer((_) => Stream.value(firebaseUser));

        final result = await repository.authStateChanges().first;

        expect(result, isA<AppUser>());
        expect(result?.uid, 'test-uid');
        expect(result?.email, 'test@example.com');

        verify(() => remoteDataSource.authStateChanges()).called(1);
      });

      test(
        'should emit null when Firebase user is not authenticated',
        () async {
          when(() => remoteDataSource.authStateChanges())
              .thenAnswer((_) => Stream.value(null));

          final result = await repository.authStateChanges().first;

          expect(result, isNull);

          verify(() => remoteDataSource.authStateChanges()).called(1);
        },
      );

      test('should use empty email when Firebase user email is null', () async {
        when(() => firebaseUser.uid).thenReturn('test-uid');
        when(() => firebaseUser.email).thenReturn(null);

        when(() => remoteDataSource.authStateChanges())
            .thenAnswer((_) => Stream.value(firebaseUser));

        final result = await repository.authStateChanges().first;

        expect(result, isA<AppUser>());
        expect(result?.uid, 'test-uid');
        expect(result?.email, '');

        verify(() => remoteDataSource.authStateChanges()).called(1);
      });
    });

    group('signIn', () {
      test('should return AppUser when sign in succeeds', () async {
        when(() => firebaseUser.uid).thenReturn('test-uid');
        when(() => firebaseUser.email).thenReturn('test@example.com');

        when(() => remoteDataSource.signIn('test@example.com', 'password123'))
            .thenAnswer((_) async => firebaseUser);

        final result = await repository.signIn(
          'test@example.com',
          'password123',
        );

        expect(result.isRight(), isTrue);

        result.match(
          (failure) => fail('Expected success but got: ${failure.message}'),
          (user) {
            expect(user.uid, 'test-uid');
            expect(user.email, 'test@example.com');
          },
        );

        verify(() => remoteDataSource.signIn('test@example.com', 'password123'))
            .called(1);
      });

      test(
        'should return AuthFailure when Firebase throws an exception',
        () async {
          when(() => remoteDataSource.signIn('test@example.com', 'password123'))
              .thenThrow(FirebaseAuthException(code: 'user-not-found'));

          final result = await repository.signIn(
            'test@example.com',
            'password123',
          );

          expect(
            result.fold((failure) => failure, (_) => null),
            isA<AuthFailure>(),
          );

          verify(
            () => remoteDataSource.signIn('test@example.com', 'password123'),
          ).called(1);
        },
      );

      test(
        'should return AuthFailure when an unexpected error occurs',
        () async {
          when(() => remoteDataSource.signIn('test@example.com', 'password123'))
              .thenThrow(Exception('Unexpected error'));

          final result = await repository.signIn(
            'test@example.com',
            'password123',
          );

          expect(
            result.fold((failure) => failure, (_) => null),
            isA<AuthFailure>(),
          );

          verify(
            () => remoteDataSource.signIn('test@example.com', 'password123'),
          ).called(1);
        },
      );
    });

    group('signUp', () {
      test('should return AppUser when sign up succeeds', () async {
        when(() => firebaseUser.uid).thenReturn('new-user-uid');
        when(() => firebaseUser.email).thenReturn('test@example.com');

        when(() => remoteDataSource.signUp('test@example.com', 'password123'))
            .thenAnswer((_) async => firebaseUser);

        final result = await repository.signUp(
          'test@example.com',
          'password123',
        );

        expect(result.isRight(), isTrue);

        result.match(
          (failure) => fail('Expected success but got: ${failure.message}'),
          (user) {
            expect(user.uid, 'new-user-uid');
            expect(user.email, 'test@example.com');
          },
        );

        verify(() => remoteDataSource.signUp('test@example.com', 'password123'))
            .called(1);
      });

      test(
        'should return AuthFailure when Firebase throws an exception',
        () async {
          when(() => remoteDataSource.signUp('test@example.com', 'password123'))
              .thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

          final result = await repository.signUp(
            'test@example.com',
            'password123',
          );

          expect(
            result.fold((failure) => failure, (_) => null),
            isA<AuthFailure>(),
          );

          verify(
            () => remoteDataSource.signUp('test@example.com', 'password123'),
          ).called(1);
        },
      );

      test(
        'should return AuthFailure when an unexpected error occurs',
        () async {
          when(() => remoteDataSource.signUp('test@example.com', 'password123'))
              .thenThrow(Exception('Unexpected error'));

          final result = await repository.signUp(
            'test@example.com',
            'password123',
          );

          expect(
            result.fold((failure) => failure, (_) => null),
            isA<AuthFailure>(),
          );

          verify(
            () => remoteDataSource.signUp('test@example.com', 'password123'),
          ).called(1);
        },
      );
    });

    group('signOut', () {
      test('should return Right(null) when sign out succeeds', () async {
        when(() => remoteDataSource.signOut()).thenAnswer((_) async {});

        final result = await repository.signOut();

        expect(result.isRight(), isTrue);

        verify(() => remoteDataSource.signOut()).called(1);
      });

      test('should return AuthFailure when sign out fails', () async {
        when(() => remoteDataSource.signOut())
            .thenThrow(Exception('Sign out failed'));

        final result = await repository.signOut();

        expect(
          result.fold((failure) => failure, (_) => null),
          isA<AuthFailure>(),
        );

        verify(() => remoteDataSource.signOut()).called(1);
      });
    });
  });
}
