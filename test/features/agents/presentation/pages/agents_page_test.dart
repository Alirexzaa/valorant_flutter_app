import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:new_block/features/agents/domain/entities/agent.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_bloc.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_event.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_state.dart';
import 'package:new_block/features/agents/presentation/pages/agents_page.dart';
import 'package:new_block/core/widgets/error_view_widget.dart';
import 'package:new_block/core/widgets/shimmer_loading_widget.dart';

class MockAgentsBloc extends MockBloc<AgentsEvent, AgentsState>
    implements AgentsBloc {}

class FakeAgentsEvent extends Fake implements AgentsEvent {}

const tAgent = Agent(
  id: '1',
  name: 'Jett',
  role: 'Duelist',
  imageUrl: 'https://example.com/jett.png',
  description: 'A fast and agile duelist.',
  fullPortrait: 'https://example.com/jett-full.png',
  backgroundImage: '',
  backgroundColors: [],
  abilities: [],
);

void main() {
  late MockAgentsBloc mockAgentsBloc;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(FakeAgentsEvent());
  });

  setUp(() {
    mockAgentsBloc = MockAgentsBloc();

    when(() => mockAgentsBloc.stream)
        .thenAnswer((_) => const Stream<AgentsState>.empty());

    when(() => mockAgentsBloc.state).thenReturn(const AgentsState.initial());

    when(() => mockAgentsBloc.add(any())).thenReturn(null);

    router = GoRouter(
      initialLocation: '/agents',
      routes: [
        GoRoute(
          path: '/agents',
          builder: (context, state) => BlocProvider<AgentsBloc>.value(
            value: mockAgentsBloc,
            child: const AgentsPage(),
          ),
          routes: [
            GoRoute(
              path: 'details',
              builder: (context, state) {
                final agent = state.extra as Agent;

                return Scaffold(body: Text('Details: ${agent.name}'));
              },
            ),
          ],
        ),
      ],
    );
  });

  tearDown(() {
    router.dispose();
  });

  Widget buildSubject() {
    return MaterialApp.router(routerConfig: router);
  }

  group('AgentsPage Widget Tests', () {
    testWidgets('dispatches FetchAgentsEvent when page opens', (tester) async {
      await tester.pumpWidget(buildSubject());

      verify(() => mockAgentsBloc.add(any(that: isA<FetchAgentsEvent>())))
          .called(1);
    });

    testWidgets('shows ShimmerLoadingWidget when state is Loading', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state).thenReturn(const AgentsState.loading());

      await tester.pumpWidget(buildSubject());

      expect(find.byType(ShimmerLoadingWidget), findsOneWidget);
    });

    testWidgets('shows GridView and agent information when state is Success', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([tAgent], []));

      await tester.pumpWidget(buildSubject());
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Jett'), findsOneWidget);
      expect(find.text('Duelist'), findsOneWidget);
    });

    testWidgets('shows an empty GridView when agent list is empty', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([], []));

      await tester.pumpWidget(buildSubject());

      expect(find.byType(GridView), findsOneWidget);
      expect(find.text('Jett'), findsNothing);
    });

    testWidgets('shows ErrorViewWidget when state is Error', (tester) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.error('Network error'));

      await tester.pumpWidget(buildSubject());

      expect(find.byType(ErrorViewWidget), findsOneWidget);
      expect(find.text('Network error'), findsOneWidget);
    });

    testWidgets('dispatches FetchAgentsEvent when retry is tapped', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.error('Network error'));

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      verify(() => mockAgentsBloc.add(any(that: isA<FetchAgentsEvent>())))
          .called(2);
    });

    testWidgets('navigates to agent details when an agent card is tapped', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([tAgent], []));

      await tester.pumpWidget(buildSubject());

      // Allow the card entrance animation to finish.
      await tester.pump(const Duration(seconds: 2));

      final agentCard = find
          .ancestor(
            of: find.text('Jett'),
            matching: find.byType(GestureDetector),
          )
          .first;

      await tester.ensureVisible(agentCard);
      await tester.pump();

      await tester.tap(agentCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Details: Jett'), findsOneWidget);
    });
  });
}
