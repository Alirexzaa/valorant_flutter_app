import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';

import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/features/agents/domain/entities/agent.dart';
import 'package:new_block/features/agents/domain/usecases/get_agents_usecase.dart';
import 'package:new_block/features/agents/domain/usecases/toggle_favorite_usecase.dart';
import 'package:new_block/features/agents/domain/usecases/get_favorite_ids_usecase.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_bloc.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_event.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_state.dart';

class MockGetAgentsUseCase extends Mock implements GetAgentsUseCase {}

class MockToggleFavoriteUseCase extends Mock implements ToggleFavoriteUseCase {}

class MockGetFavoriteIdsUseCase extends Mock implements GetFavoriteIdsUseCase {}

void main() {
  late MockGetAgentsUseCase mockGetAgentsUseCase;
  late MockToggleFavoriteUseCase mockToggleFavoriteUseCase;
  late MockGetFavoriteIdsUseCase mockGetFavoriteIdsUseCase;
  late AgentsBloc bloc;
  late Completer<Either<Failure, List<String>>> staleFavorites;
  const tAgents = [
    Agent(
      id: '1',
      name: 'Jett',
      role: 'Duelist',
      imageUrl: 'url1',
      description: '',
      fullPortrait: '',
      backgroundImage: '',
      backgroundColors: [],
      abilities: [],
    ),
    Agent(
      id: '2',
      name: 'Omen',
      role: 'Controller',
      imageUrl: 'url2',
      description: '',
      fullPortrait: '',
      backgroundImage: '',
      backgroundColors: [],
      abilities: [],
    ),
  ];

  setUp(() {
    mockGetAgentsUseCase = MockGetAgentsUseCase();
    mockToggleFavoriteUseCase = MockToggleFavoriteUseCase();
    mockGetFavoriteIdsUseCase = MockGetFavoriteIdsUseCase();

    bloc = AgentsBloc(
      getAgentsUseCase: mockGetAgentsUseCase,
      toggleFavoriteUseCase: mockToggleFavoriteUseCase,
      getFavoriteIdsUseCase: mockGetFavoriteIdsUseCase,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('AgentsBloc', () {
    test('initial state should be AgentsInitial', () {
      expect(bloc.state, const AgentsState.initial());
    });

    blocTest<AgentsBloc, AgentsState>(
      'emits [Loading, Success] when FetchAgentsEvent is added and UseCase succeeds',
      build: () {
        when(() => mockGetAgentsUseCase())
            .thenAnswer((_) async => const Right(tAgents));
        when(() => mockGetFavoriteIdsUseCase())
            .thenAnswer((_) async => const Right([]));
        return bloc;
      },
      act: (bloc) => bloc.add(const FetchAgentsEvent()),
      expect: () => [
        const AgentsState.loading(),
        const AgentsState.success(tAgents, []),
      ],
    );

    blocTest<AgentsBloc, AgentsState>(
      'emits [Loading, Error] when FetchAgentsEvent is added and UseCase returns Failure',
      build: () {
        when(
          () => mockGetAgentsUseCase(),
        ).thenAnswer((_) async => const Left(ServerFailure('Network Error')));
        when(() => mockGetFavoriteIdsUseCase())
            .thenAnswer((_) async => const Right([]));
        return bloc;
      },
      act: (bloc) => bloc.add(const FetchAgentsEvent()),
      expect: () => [
        const AgentsState.loading(),
        const AgentsState.error('Network Error'),
      ],
    );

    blocTest<AgentsBloc, AgentsState>(
      'ignores stale favorites response after user logs out',
      build: () {
        var favoriteCallCount = 0;
        staleFavorites = Completer<Either<Failure, List<String>>>();

        when(() => mockGetAgentsUseCase())
            .thenAnswer((_) async => const Right(tAgents));

        when(() => mockGetFavoriteIdsUseCase()).thenAnswer((_) {
          favoriteCallCount++;

          if (favoriteCallCount == 1) {
            return Future.value(const Right(['1']));
          }

          return staleFavorites.future;
        });

        return bloc;
      },
      act: (bloc) async {
        final firstSuccess = bloc.stream.firstWhere(
          (state) => state is AgentsSuccess,
        );

        bloc.add(const FetchAgentsEvent());
        await firstSuccess;

        final authLoading = bloc.stream.firstWhere(
          (state) => state is AgentsLoading,
        );

        bloc.add(const AuthUserChangedEvent('user-1'));
        await authLoading;

        final loggedOut = bloc.stream.firstWhere(
          (state) => state is AgentsInitial,
        );

        bloc.add(const AuthUserChangedEvent(null));
        await loggedOut;

        staleFavorites.complete(const Right(['1']));

        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const AgentsState.loading(),
        const AgentsState.success(tAgents, ['1']),
        const AgentsState.loading(),
        const AgentsState.initial(),
      ],
    );
  });
  blocTest<AgentsBloc, AgentsState>(
    'resets state when user logs out',
    build: () {
      when(() => mockGetAgentsUseCase())
          .thenAnswer((_) async => const Right(tAgents));

      when(() => mockGetFavoriteIdsUseCase())
          .thenAnswer((_) async => const Right(['1']));

      return bloc;
    },
    act: (bloc) async {
      bloc.add(const FetchAgentsEvent());
      await bloc.stream.firstWhere((state) => state is AgentsSuccess);

      bloc.add(const AuthUserChangedEvent('user-1'));
      await bloc.stream.firstWhere(
        (state) => state is AgentsSuccess && state.favoriteIds.isNotEmpty,
      );

      bloc.add(const AuthUserChangedEvent(null));
    },
    expect: () => [
      const AgentsState.loading(),
      const AgentsState.success(tAgents, ['1']),
      const AgentsState.loading(),
      const AgentsState.success(tAgents, ['1']),
      const AgentsState.initial(),
    ],
  );
}
