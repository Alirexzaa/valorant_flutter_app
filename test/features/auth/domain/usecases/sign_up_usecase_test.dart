import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/features/auth/domain/entities/app_user.dart';
import 'package:new_block/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:new_block/core/errors/failures.dart';

import '../mocks/auth_repository_mock.dart';

void main() {
  late AuthRepositoryMock repository;
  late SignUpUseCase useCase;

  const testUser = AppUser(uid: 'new-user-uid', email: 'test@example.com');

  setUp(() {
    repository = AuthRepositoryMock();
    useCase = SignUpUseCase(repository);
  });

  group('SignUpUseCase', () {
    test('should call repository.signUp with correct credentials', () async {
      when(() => repository.signUp('test@example.com', 'password123'))
          .thenAnswer((_) async => Right(testUser));

      final result = await useCase('test@example.com', 'password123');

      expect(result, Right(testUser));

      verify(() => repository.signUp('test@example.com', 'password123'))
          .called(1);
    });

    test('should return failure when repository signUp fails', () async {
      const failure = AuthFailure('Invalid credentials');

      when(() => repository.signUp('test@example.com', 'wrong-password'))
          .thenAnswer((_) async => const Left(failure));

      final result = await useCase('test@example.com', 'wrong-password');

      expect(result, const Left(failure));

      verify(() => repository.signUp('test@example.com', 'wrong-password'))
          .called(1);
    });
  });
}
