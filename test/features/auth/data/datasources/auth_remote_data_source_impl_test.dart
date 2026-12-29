import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/features/auth/data/datasources/auth_remote_data_source_impl.dart';

import '../mocks/firebase_auth_mock.dart';

void main() {
  late FirebaseAuthMock firebaseAuth;
  late AuthRemoteDataSourceImpl dataSource;
  late FirebaseUserMock firebaseUser;
  late UserCredentialMock userCredential;

  setUp(() {
    firebaseAuth = FirebaseAuthMock();
    dataSource = AuthRemoteDataSourceImpl(firebaseAuth: firebaseAuth);
    firebaseUser = FirebaseUserMock();
    userCredential = UserCredentialMock();
  });

  group('AuthRemoteDataSourceImpl', () {
    group('authStateChanges', () {
      test('should return authenticated user stream', () async {
        when(() => firebaseAuth.authStateChanges())
            .thenAnswer((_) => Stream.value(firebaseUser));

        final result = await dataSource.authStateChanges().first;

        expect(result, same(firebaseUser));
        verify(() => firebaseAuth.authStateChanges()).called(1);
      });

      test('should return null when user is not authenticated', () async {
        when(() => firebaseAuth.authStateChanges())
            .thenAnswer((_) => Stream.value(null));

        final result = await dataSource.authStateChanges().first;

        expect(result, isNull);
        verify(() => firebaseAuth.authStateChanges()).called(1);
      });
    });

    group('signIn', () {
      test('should return user when sign in succeeds', () async {
        when(
          () => firebaseAuth.signInWithEmailAndPassword(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => userCredential);

        when(() => userCredential.user).thenReturn(firebaseUser);

        final result = await dataSource.signIn(
          'test@example.com',
          'password123',
        );

        expect(result, same(firebaseUser));

        verify(
          () => firebaseAuth.signInWithEmailAndPassword(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).called(1);
      });

      test('should propagate FirebaseAuthException', () async {
        final exception = FirebaseAuthException(code: 'wrong-password');

        when(
          () => firebaseAuth.signInWithEmailAndPassword(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).thenThrow(exception);

        expect(
          () => dataSource.signIn('test@example.com', 'password123'),
          throwsA(same(exception)),
        );
      });

      test('should throw when credential user is null', () async {
        when(
          () => firebaseAuth.signInWithEmailAndPassword(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => userCredential);

        when(() => userCredential.user).thenReturn(null);

        expect(
          () => dataSource.signIn('test@example.com', 'password123'),
          throwsA(isA<TypeError>()),
        );
      });
    });

    group('signUp', () {
      test('should return user when sign up succeeds', () async {
        when(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => userCredential);

        when(() => userCredential.user).thenReturn(firebaseUser);

        final result = await dataSource.signUp(
          'test@example.com',
          'password123',
        );

        expect(result, same(firebaseUser));

        verify(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).called(1);
      });

      test('should propagate FirebaseAuthException', () async {
        final exception = FirebaseAuthException(code: 'email-already-in-use');

        when(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).thenThrow(exception);

        expect(
          () => dataSource.signUp('test@example.com', 'password123'),
          throwsA(same(exception)),
        );
      });

      test('should throw when credential user is null', () async {
        when(
          () => firebaseAuth.createUserWithEmailAndPassword(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => userCredential);

        when(() => userCredential.user).thenReturn(null);

        expect(
          () => dataSource.signUp('test@example.com', 'password123'),
          throwsA(isA<TypeError>()),
        );
      });
    });

    group('signOut', () {
      test('should complete when sign out succeeds', () async {
        when(() => firebaseAuth.signOut()).thenAnswer((_) async {});

        await expectLater(dataSource.signOut(), completes);

        verify(() => firebaseAuth.signOut()).called(1);
      });

      test('should propagate sign out errors', () async {
        final exception = FirebaseAuthException(code: 'user-not-found');

        when(() => firebaseAuth.signOut()).thenThrow(exception);

        expect(dataSource.signOut(), throwsA(same(exception)));
      });
    });
  });
}
