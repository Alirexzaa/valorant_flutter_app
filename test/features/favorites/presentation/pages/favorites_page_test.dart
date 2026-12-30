import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:new_block/l10n/app_localizations.dart';

import 'package:new_block/features/agents/domain/entities/agent.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_bloc.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_event.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_state.dart';

import 'package:new_block/features/weapons/domain/entities/weapon.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_bloc.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_event.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_state.dart';

import 'package:new_block/features/favorites/presentation/pages/favorites_page.dart';
import 'package:new_block/core/widgets/error_view_widget.dart';

class MockAgentsBloc extends MockBloc<AgentsEvent, AgentsState>
    implements AgentsBloc {}

class MockWeaponsBloc extends MockBloc<WeaponsEvent, WeaponsState>
    implements WeaponsBloc {}

class FakeAgentsEvent extends Fake implements AgentsEvent {}

class FakeWeaponsEvent extends Fake implements WeaponsEvent {}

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

const tWeapon = Weapon(
  id: '1',
  name: 'Vandal',
  category: 'Rifle',
  imageUrl: 'https://example.com/vandal.png',
  skins: [],
);

void main() {
  late MockAgentsBloc mockAgentsBloc;
  late MockWeaponsBloc mockWeaponsBloc;

  setUpAll(() {
    registerFallbackValue(FakeAgentsEvent());
    registerFallbackValue(FakeWeaponsEvent());
  });

  setUp(() {
    mockAgentsBloc = MockAgentsBloc();
    mockWeaponsBloc = MockWeaponsBloc();

    when(() => mockAgentsBloc.stream)
        .thenAnswer((_) => const Stream<AgentsState>.empty());

    when(() => mockWeaponsBloc.stream)
        .thenAnswer((_) => const Stream<WeaponsState>.empty());

    when(() => mockAgentsBloc.state).thenReturn(const AgentsState.initial());

    when(() => mockWeaponsBloc.state).thenReturn(const WeaponsState.initial());

    when(() => mockAgentsBloc.add(any())).thenReturn(null);
    when(() => mockWeaponsBloc.add(any())).thenReturn(null);
  });

  Widget buildSubject() {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('fa'),
        Locale('ar'),
        Locale('de'),
        Locale('es'),
        Locale('fr'),
        Locale('id'),
        Locale('it'),
        Locale('ja'),
        Locale('ko'),
        Locale('pl'),
        Locale('pt'),
        Locale('ru'),
        Locale('th'),
        Locale('tr'),
        Locale('vi'),
        Locale('zh'),
      ],
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AgentsBloc>.value(value: mockAgentsBloc),
          BlocProvider<WeaponsBloc>.value(value: mockWeaponsBloc),
        ],
        child: const FavoritesPage(),
      ),
    );
  }

  group('FavoritesPage Widget Tests', () {
    testWidgets('dispatches fetch events when both blocs are Initial', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      verify(() => mockAgentsBloc.add(any(that: isA<FetchAgentsEvent>())))
          .called(1);

      verify(() => mockWeaponsBloc.add(any(that: isA<FetchWeaponsEvent>())))
          .called(1);
    });

    testWidgets('shows favorite agents', (tester) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([tAgent], ['1']));

      await tester.pumpWidget(buildSubject());

      expect(find.text('Jett'), findsOneWidget);
    });

    testWidgets('shows empty state icon when there are no favorite agents', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([tAgent], []));

      await tester.pumpWidget(buildSubject());

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.text('Jett'), findsNothing);
    });

    testWidgets('shows favorite weapons', (tester) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([], []));

      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.success([tWeapon], ['1']));

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('Weapons'));
      await tester.pumpAndSettle();

      expect(find.text('Vandal'), findsOneWidget);
    });

    testWidgets('shows empty state icon when there are no favorite weapons', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([], []));

      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.success([tWeapon], []));

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('Weapons'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.gps_fixed), findsNWidgets(2));
      expect(find.text('Vandal'), findsNothing);
    });

    testWidgets('shows ErrorViewWidget when agents loading fails', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.error('Agents network error'));

      await tester.pumpWidget(buildSubject());

      expect(find.byType(ErrorViewWidget), findsOneWidget);
      expect(find.text('Agents network error'), findsOneWidget);
    });

    testWidgets('shows ErrorViewWidget when weapons loading fails', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([], []));

      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.error('Weapons network error'));

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('Weapons'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorViewWidget), findsOneWidget);
      expect(find.text('Weapons network error'), findsOneWidget);
    });

    testWidgets('dispatches FetchAgentsEvent when agents retry is tapped', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.error('Network error'));

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      verify(() => mockAgentsBloc.add(any(that: isA<FetchAgentsEvent>())))
          .called(1);
    });

    testWidgets('dispatches FetchWeaponsEvent when weapons retry is tapped', (
      tester,
    ) async {
      when(() => mockAgentsBloc.state)
          .thenReturn(const AgentsState.success([], []));

      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.error('Network error'));

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('Weapons'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      verify(() => mockWeaponsBloc.add(any(that: isA<FetchWeaponsEvent>())))
          .called(1);
    });
  });
}
