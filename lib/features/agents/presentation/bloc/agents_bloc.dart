import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_block/features/agents/domain/entities/agent.dart';
import 'package:new_block/features/agents/domain/usecases/get_agents_usecase.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_event.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_state.dart';
import 'package:new_block/features/agents/domain/usecases/toggle_favorite_usecase.dart';
import 'package:new_block/features/agents/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:rxdart/rxdart.dart';

EventTransformer<T> debounceTime<T>(Duration duration) {
  return (events, mapper) => events.debounceTime(duration).flatMap(mapper);
}

class AgentsBloc extends Bloc<AgentsEvent, AgentsState> {
  final GetAgentsUseCase getAgentsUseCase;
  final ToggleFavoriteUseCase toggleFavoriteUseCase;
  final GetFavoriteIdsUseCase getFavoriteIdsUseCase;

  List<Agent> _allAgents = [];
  String? _currentUserId;
  int _sessionVersion = 0;

  AgentsBloc({
    required this.getAgentsUseCase,
    required this.toggleFavoriteUseCase,
    required this.getFavoriteIdsUseCase,
  }) : super(const AgentsState.initial()) {
    on<FetchAgentsEvent>(_onFetchAgents, transformer: restartable());

    on<AuthUserChangedEvent>(_onAuthUserChanged);

    on<SearchAgentsEvent>(
      _onSearchAgents,
      transformer: debounceTime(const Duration(milliseconds: 500)),
    );

    on<ToggleFavoriteEvent>(_onToggleFavorite);
  }

  Future<void> _onAuthUserChanged(
    AuthUserChangedEvent event,
    Emitter<AgentsState> emit,
  ) async {
    if (_currentUserId == event.userId) return;

    _currentUserId = event.userId;
    final requestVersion = ++_sessionVersion;

    if (event.userId == null) {
      emit(const AgentsState.initial());
      return;
    }

    if (_allAgents.isEmpty) {
      add(const FetchAgentsEvent());
      return;
    }

    emit(const AgentsState.loading());

    final result = await getFavoriteIdsUseCase();

    if (emit.isDone || requestVersion != _sessionVersion) return;

    result.fold(
      (failure) => emit(AgentsState.error(failure.message)),
      (favoriteIds) => emit(AgentsState.success(_allAgents, favoriteIds)),
    );
  }

  Future<void> _onFetchAgents(
    FetchAgentsEvent event,
    Emitter<AgentsState> emit,
  ) async {
    final requestVersion = _sessionVersion;

    emit(const AgentsState.loading());

    final result = await getAgentsUseCase();

    if (emit.isDone || requestVersion != _sessionVersion) return;

    if (result.isLeft()) {
      result.fold(
        (failure) => emit(AgentsState.error(failure.message)),
        (_) {},
      );
      return;
    }

    final agents = result.getRight().toNullable()!;

    final favoritesResult = await getFavoriteIdsUseCase();

    if (emit.isDone || requestVersion != _sessionVersion) return;

    favoritesResult.fold(
      (failure) => emit(AgentsState.error(failure.message)),
      (favoriteIds) {
        _allAgents = agents;
        emit(AgentsState.success(agents, favoriteIds));
      },
    );
  }

  Future<void> _onToggleFavorite(
    ToggleFavoriteEvent event,
    Emitter<AgentsState> emit,
  ) async {
    final requestVersion = _sessionVersion;

    final toggleResult = await toggleFavoriteUseCase(
      event.agentId,
      event.isFavorite,
    );

    if (emit.isDone || requestVersion != _sessionVersion) return;

    toggleResult.fold((failure) => emit(AgentsState.error(failure.message)), (
      _,
    ) {
      if (state is AgentsSuccess) {
        final currentState = state as AgentsSuccess;
        final newFavorites = List<String>.from(currentState.favoriteIds);

        if (event.isFavorite) {
          if (!newFavorites.contains(event.agentId)) {
            newFavorites.add(event.agentId);
          }
        } else {
          newFavorites.remove(event.agentId);
        }

        emit(AgentsState.success(currentState.agents, newFavorites));
      }
    });
  }

  void _onSearchAgents(SearchAgentsEvent event, Emitter<AgentsState> emit) {
    if (_allAgents.isEmpty || state is! AgentsSuccess) return;

    final query = event.query.toLowerCase().trim();
    final currentState = state as AgentsSuccess;

    if (query.isEmpty) {
      emit(AgentsState.success(_allAgents, currentState.favoriteIds));
    } else {
      final filteredAgents = _allAgents
          .where((agent) => agent.name.toLowerCase().contains(query))
          .toList();

      emit(AgentsState.success(filteredAgents, currentState.favoriteIds));
    }
  }
}
