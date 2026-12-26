import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:new_block/core/errors/failures.dart';

import 'package:new_block/features/weapons/domain/entities/weapon.dart';
import 'package:new_block/features/weapons/domain/usecases/get_weapons_usecase.dart';
import 'package:new_block/features/weapons/domain/usecases/get_favorite_weapon_ids_usecase.dart';
import 'package:new_block/features/weapons/domain/usecases/toggle_weapon_favorite_usecase.dart';

import 'package:new_block/features/weapons/presentation/bloc/weapons_bloc.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_event.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_state.dart';

// Mock classes
class MockGetWeaponsUseCase extends Mock implements GetWeaponsUseCase {}

class MockGetFavoriteWeaponIdsUseCase extends Mock
    implements GetFavoriteWeaponIdsUseCase {}

class MockToggleWeaponFavoriteUseCase extends Mock
    implements ToggleWeaponFavoriteUseCase {}

// Test data
const tWeapons = [
  Weapon(
    id: 'weapon-1',
    name: 'Vandal',
    category: 'Rifles',
    imageUrl: 'image-url',
    skins: [],
  ),
];

void main() {
  late MockGetWeaponsUseCase mockGetWeaponsUseCase;
  late MockGetFavoriteWeaponIdsUseCase mockGetFavoriteIdsUseCase;
  late MockToggleWeaponFavoriteUseCase mockToggleFavoriteUseCase;

  setUp(() {
    mockGetWeaponsUseCase = MockGetWeaponsUseCase();
    mockGetFavoriteIdsUseCase = MockGetFavoriteWeaponIdsUseCase();
    mockToggleFavoriteUseCase = MockToggleWeaponFavoriteUseCase();
  });

  WeaponsBloc createBloc() {
    return WeaponsBloc(
      getWeaponsUseCase: mockGetWeaponsUseCase,
      toggleFavoriteUseCase: mockToggleFavoriteUseCase,
      getFavoriteIdsUseCase: mockGetFavoriteIdsUseCase,
    );
  }

  group('WeaponsBloc', () {
    test('initial state should be WeaponsInitial', () {
      final bloc = createBloc();
      addTearDown(bloc.close);

      expect(bloc.state, const WeaponsState.initial());
    });

    blocTest<WeaponsBloc, WeaponsState>(
      'emits [Loading, Error] when GetWeaponsUseCase returns a Failure',
      build: () {
        const errorMessage = 'Unable to load weapons';

        when(() => mockGetWeaponsUseCase())
            .thenAnswer((_) async => const Left(ServerFailure(errorMessage)));

        when(() => mockGetFavoriteIdsUseCase())
            .thenAnswer((_) async => const Right(<String>[]));

        return createBloc();
      },
      act: (bloc) => bloc.add(const FetchWeaponsEvent()),
      expect: () => [
        const WeaponsState.loading(),
        const WeaponsState.error('Unable to load weapons'),
      ],
    );

    blocTest<WeaponsBloc, WeaponsState>(
      'emits [Loading, Success] when FetchWeaponsEvent is added',
      build: () {
        when(() => mockGetWeaponsUseCase())
            .thenAnswer((_) async => const Right(tWeapons));

        when(() => mockGetFavoriteIdsUseCase())
            .thenAnswer((_) async => const Right(['weapon-1']));

        return createBloc();
      },
      act: (bloc) => bloc.add(const FetchWeaponsEvent()),
      expect: () => [
        const WeaponsState.loading(),
        const WeaponsState.success(tWeapons, ['weapon-1']),
      ],
    );
  });
}
