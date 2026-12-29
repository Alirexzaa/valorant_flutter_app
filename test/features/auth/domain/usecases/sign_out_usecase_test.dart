import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:new_block/core/errors/failures.dart';

import '../mocks/auth_repository_mock.dart';

void main() {
  late AuthRepositoryMock repository;
  late SignOutUseCase useCase;

  setUp(() {
    repository = AuthRepositoryMock();
    useCase = SignOutUseCase(repository);
  });

  group('SignOutUseCase', () {
    test('should return Right(null) when sign out succeeds', () async {
      when(() => repository.signOut()).thenAnswer((_) async => Right(null));

      final result = await useCase();

      expect(result, Right(null));

      verify(() => repository.signOut()).called(1);
    });

    test('should return Failure when sign out fails', () async {
      const failure = AuthFailure('Invalid credentials');

      when(() => repository.signOut())
          .thenAnswer((_) async => const Left(failure));

      final result = await useCase();

      expect(result, const Left(failure));

      verify(() => repository.signOut()).called(1);
    });
  });
}
