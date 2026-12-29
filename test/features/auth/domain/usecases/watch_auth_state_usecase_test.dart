import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/features/auth/domain/entities/app_user.dart';
import 'package:new_block/features/auth/domain/usecases/watch_auth_state_usecase.dart';

import '../mocks/auth_repository_mock.dart';

void main() {
  late AuthRepositoryMock repository;
  late WatchAuthStateUseCase useCase;

  const testUser = AppUser(uid: 'test-uid', email: 'test@example.com');

  setUp(() {
    repository = AuthRepositoryMock();
    useCase = WatchAuthStateUseCase(repository);
  });

  group('WatchAuthStateUseCase', () {
    test('should emit AppUser when user is authenticated', () async {
      when(() => repository.authStateChanges())
          .thenAnswer((_) => Stream.value(testUser));

      final result = await useCase().first;

      expect(result, testUser);

      verify(() => repository.authStateChanges()).called(1);
    });

    test('should emit null when user is not authenticated', () async {
      when(() => repository.authStateChanges())
          .thenAnswer((_) => Stream.value(null));

      final result = await useCase().first;

      expect(result, isNull);

      verify(() => repository.authStateChanges()).called(1);
    });
  });
}
