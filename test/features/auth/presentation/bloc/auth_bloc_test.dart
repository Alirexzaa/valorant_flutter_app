import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/auth/domain/entities/app_user.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_event.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_state.dart';

import 'mocks/auth_usecases_mock.dart';

void main() {
  late SignInUseCaseMock signInUseCase;
  late SignUpUseCaseMock signUpUseCase;
  late SignOutUseCaseMock signOutUseCase;
  late WatchAuthStateUseCaseMock watchAuthStateUseCase;
  late StreamController<AppUser?> authStateController;

  const testUser = AppUser(uid: 'test-uid', email: 'test@example.com');

  setUp(() {
    signInUseCase = SignInUseCaseMock();
    signUpUseCase = SignUpUseCaseMock();
    signOutUseCase = SignOutUseCaseMock();
    watchAuthStateUseCase = WatchAuthStateUseCaseMock();

    when(() => watchAuthStateUseCase())
        .thenAnswer((_) => const Stream<AppUser?>.empty());
  });

  AuthBloc buildBloc() {
    return AuthBloc(
      signInUseCase: signInUseCase,
      signUpUseCase: signUpUseCase,
      signOutUseCase: signOutUseCase,
      watchAuthStateUseCase: watchAuthStateUseCase,
    );
  }

  group('AuthBloc', () {
    group('AuthSubscriptionRequested', () {
      blocTest<AuthBloc, AuthState>(
        'should emit initial when no user is authenticated',
        setUp: () {
          when(() => watchAuthStateUseCase())
              .thenAnswer((_) => Stream.value(null));
        },
        build: buildBloc,
        expect: () => [const AuthState.checking(), const AuthState.initial()],
      );

      blocTest<AuthBloc, AuthState>(
        'should emit success when a user is authenticated',
        setUp: () {
          when(() => watchAuthStateUseCase())
              .thenAnswer((_) => Stream.value(testUser));
        },
        build: buildBloc,
        expect: () => [
          const AuthState.checking(),
          const AuthState.success(testUser),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'should emit error when auth stream fails',
        setUp: () {
          when(() => watchAuthStateUseCase())
              .thenAnswer((_) => Stream.error(Exception('Stream failed')));
        },
        build: buildBloc,
        expect: () => [
          const AuthState.checking(),
          const AuthState.error('Failed to monitor authentication state'),
        ],
      );
    });

    group('SignInRequested', () {
      blocTest<AuthBloc, AuthState>(
        'should emit loading and error when sign in fails',
        setUp: () {
          when(() => signInUseCase('test@example.com', 'password123'))
              .thenAnswer(
                (_) async => Left(const AuthFailure('Invalid credentials')),
              );
        },
        build: buildBloc,
        act: (bloc) {
          bloc.add(const SignInRequested('test@example.com', 'password123'));
        },
        expect: () => [
          const AuthState.checking(),
          const AuthState.loading(),
          const AuthState.error('Invalid credentials'),
        ],
        verify: (_) {
          verify(() => signInUseCase('test@example.com', 'password123'))
              .called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'should emit success when sign in succeeds and auth stream emits user',
        setUp: () {
          final controller = StreamController<AppUser?>();

          when(() => watchAuthStateUseCase())
              .thenAnswer((_) => controller.stream);

          when(() => signInUseCase('test@example.com', 'password123'))
              .thenAnswer((_) async {
                controller.add(testUser);
                return Right(testUser);
              });

          addTearDown(controller.close);
        },
        build: buildBloc,
        act: (bloc) {
          bloc.add(const SignInRequested('test@example.com', 'password123'));
        },
        expect: () => [
          const AuthState.checking(),
          const AuthState.loading(),
          const AuthState.success(testUser),
        ],
        verify: (_) {
          verify(() => signInUseCase('test@example.com', 'password123'))
              .called(1);
        },
      );
    });

    group('SignUpRequested', () {
      blocTest<AuthBloc, AuthState>(
        'should emit loading and error when sign up fails',
        setUp: () {
          when(() => signUpUseCase('test@example.com', 'password123'))
              .thenAnswer(
                (_) async => Left(const AuthFailure('Email already in use')),
              );
        },
        build: buildBloc,
        act: (bloc) {
          bloc.add(const SignUpRequested('test@example.com', 'password123'));
        },
        expect: () => [
          const AuthState.checking(),
          const AuthState.loading(),
          const AuthState.error('Email already in use'),
        ],
        verify: (_) {
          verify(() => signUpUseCase('test@example.com', 'password123'))
              .called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'should emit success when sign up succeeds and auth stream emits user',
        setUp: () {
          final controller = StreamController<AppUser?>();

          when(() => watchAuthStateUseCase())
              .thenAnswer((_) => controller.stream);

          when(() => signUpUseCase('test@example.com', 'password123'))
              .thenAnswer((_) async {
                controller.add(testUser);
                return Right(testUser);
              });

          addTearDown(controller.close);
        },
        build: buildBloc,
        act: (bloc) {
          bloc.add(const SignUpRequested('test@example.com', 'password123'));
        },
        expect: () => [
          const AuthState.checking(),
          const AuthState.loading(),
          const AuthState.success(testUser),
        ],
        verify: (_) {
          verify(() => signUpUseCase('test@example.com', 'password123'))
              .called(1);
        },
      );
    });

    group('SignOutRequested', () {
      blocTest<AuthBloc, AuthState>(
        'should emit loading and error when sign out fails',
        setUp: () {
          when(
            () => signOutUseCase(),
          ).thenAnswer((_) async => Left(const AuthFailure('Sign out failed')));
        },
        build: buildBloc,
        act: (bloc) {
          bloc.add(const SignOutRequested());
        },
        expect: () => [
          const AuthState.checking(),
          const AuthState.loading(),
          const AuthState.error('Sign out failed'),
        ],
        verify: (_) {
          verify(() => signOutUseCase()).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'should emit initial after successful sign out',
        setUp: () {
          authStateController = StreamController<AppUser?>();

          when(() => watchAuthStateUseCase())
              .thenAnswer((_) => authStateController.stream);

          when(() => signOutUseCase()).thenAnswer((_) async {
            authStateController.add(null);
            return const Right(null);
          });

          addTearDown(authStateController.close);
        },
        build: buildBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);

          authStateController.add(testUser);

          await Future<void>.delayed(Duration.zero);

          bloc.add(const SignOutRequested());
        },
        expect: () => [
          const AuthState.checking(),
          const AuthState.success(testUser),
          AuthState.loading(user: testUser),
          const AuthState.initial(),
        ],
        verify: (_) {
          verify(() => signOutUseCase()).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'should preserve current user when sign out fails',
        setUp: () {
          authStateController = StreamController<AppUser?>();

          when(() => watchAuthStateUseCase())
              .thenAnswer((_) => authStateController.stream);

          when(
            () => signOutUseCase(),
          ).thenAnswer((_) async => Left(const AuthFailure('Sign out failed')));

          addTearDown(authStateController.close);
        },
        build: buildBloc,
        act: (bloc) async {
          await Future<void>.delayed(Duration.zero);

          authStateController.add(testUser);

          await Future<void>.delayed(Duration.zero);

          bloc.add(const SignOutRequested());
        },
        expect: () => [
          const AuthState.checking(),
          const AuthState.success(testUser),
          AuthState.loading(user: testUser),
          const AuthState.error('Sign out failed', user: testUser),
        ],
        verify: (_) {
          verify(() => signOutUseCase()).called(1);
        },
      );
    });
  });
}
