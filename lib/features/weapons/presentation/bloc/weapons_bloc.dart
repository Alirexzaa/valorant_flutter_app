import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:new_block/features/weapons/domain/entities/weapon.dart';
import 'package:new_block/features/weapons/domain/usecases/get_favorite_weapon_ids_usecase.dart';
import 'package:new_block/features/weapons/domain/usecases/get_weapons_usecase.dart';
import 'package:new_block/features/weapons/domain/usecases/toggle_weapon_favorite_usecase.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_event.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_state.dart';

class WeaponsBloc extends Bloc<WeaponsEvent, WeaponsState> {
  final GetWeaponsUseCase getWeaponsUseCase;
  final ToggleWeaponFavoriteUseCase toggleFavoriteUseCase;
  final GetFavoriteWeaponIdsUseCase getFavoriteIdsUseCase;

  List<Weapon> _allWeapons = [];
  String? _currentUserId;
  int _sessionVersion = 0;

  WeaponsBloc({
    required this.getWeaponsUseCase,
    required this.toggleFavoriteUseCase,
    required this.getFavoriteIdsUseCase,
  }) : super(const WeaponsState.initial()) {
    on<FetchWeaponsEvent>(_onFetchWeapons, transformer: restartable());

    on<AuthUserChangedEvent>(_onAuthUserChanged);

    on<ToggleWeaponFavoriteEvent>(_onToggleFavorite);
  }

  Future<void> _onAuthUserChanged(
    AuthUserChangedEvent event,
    Emitter<WeaponsState> emit,
  ) async {
    if (_currentUserId == event.userId) return;

    _currentUserId = event.userId;
    final requestVersion = ++_sessionVersion;

    if (event.userId == null) {
      emit(const WeaponsState.initial());
      return;
    }

    if (_allWeapons.isEmpty) {
      add(const FetchWeaponsEvent());
      return;
    }

    emit(const WeaponsState.loading());

    final result = await getFavoriteIdsUseCase();

    if (emit.isDone || requestVersion != _sessionVersion) return;

    result.fold(
      (failure) => emit(WeaponsState.error(failure.message)),
      (favoriteIds) => emit(WeaponsState.success(_allWeapons, favoriteIds)),
    );
  }

  Future<void> _onFetchWeapons(
    FetchWeaponsEvent event,
    Emitter<WeaponsState> emit,
  ) async {
    final requestVersion = _sessionVersion;

    emit(const WeaponsState.loading());

    final result = await getWeaponsUseCase();

    if (emit.isDone || requestVersion != _sessionVersion) return;

    if (result.isLeft()) {
      result.fold(
        (failure) => emit(WeaponsState.error(failure.message)),
        (_) {},
      );
      return;
    }

    final weapons = result.getRight().toNullable()!;

    final favoritesResult = await getFavoriteIdsUseCase();

    if (emit.isDone || requestVersion != _sessionVersion) return;

    favoritesResult.fold(
      (failure) => emit(WeaponsState.error(failure.message)),
      (favoriteIds) {
        _allWeapons = weapons;
        emit(WeaponsState.success(weapons, favoriteIds));
      },
    );
  }

  Future<void> _onToggleFavorite(
    ToggleWeaponFavoriteEvent event,
    Emitter<WeaponsState> emit,
  ) async {
    final requestVersion = _sessionVersion;

    final result = await toggleFavoriteUseCase(
      event.weaponId,
      event.isFavorite,
    );

    if (emit.isDone || requestVersion != _sessionVersion) return;

    result.fold((failure) => emit(WeaponsState.error(failure.message)), (_) {
      if (state is WeaponsSuccess) {
        final currentState = state as WeaponsSuccess;
        final newFavorites = List<String>.from(currentState.favoriteIds);

        if (event.isFavorite) {
          if (!newFavorites.contains(event.weaponId)) {
            newFavorites.add(event.weaponId);
          }
        } else {
          newFavorites.remove(event.weaponId);
        }

        emit(WeaponsState.success(currentState.weapons, newFavorites));
      }
    });
  }
}
