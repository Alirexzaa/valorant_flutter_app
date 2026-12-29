import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:new_block/core/widgets/error_view_widget.dart';
import 'package:new_block/features/weapons/domain/entities/weapon.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_bloc.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_event.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_state.dart';
import 'package:new_block/features/weapons/presentation/pages/weapons_page.dart';

class MockWeaponsBloc extends MockBloc<WeaponsEvent, WeaponsState>
    implements WeaponsBloc {}

class FakeWeaponsEvent extends Fake implements WeaponsEvent {}

const tVandal = Weapon(
  id: '1',
  name: 'Vandal',
  category: 'Rifle',
  imageUrl: 'https://example.com/vandal.png',
  skins: [],
);

const tOperator = Weapon(
  id: '2',
  name: 'Operator',
  category: 'Sniper',
  imageUrl: 'https://example.com/operator.png',
  skins: [],
);

const tClassic = Weapon(
  id: '3',
  name: 'Classic',
  category: 'Sidearm',
  imageUrl: 'https://example.com/classic.png',
  skins: [],
);

void main() {
  late MockWeaponsBloc mockWeaponsBloc;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(FakeWeaponsEvent());
  });

  setUp(() {
    mockWeaponsBloc = MockWeaponsBloc();

    when(() => mockWeaponsBloc.stream)
        .thenAnswer((_) => const Stream<WeaponsState>.empty());

    when(() => mockWeaponsBloc.state).thenReturn(const WeaponsState.initial());

    when(() => mockWeaponsBloc.add(any())).thenReturn(null);

    router = GoRouter(
      initialLocation: '/weapons',
      routes: [
        GoRoute(
          path: '/weapons',
          builder: (context, state) => BlocProvider<WeaponsBloc>.value(
            value: mockWeaponsBloc,
            child: const WeaponsPage(),
          ),
          routes: [
            GoRoute(
              path: 'details',
              builder: (context, state) {
                final weapon = state.extra as Weapon;

                return Scaffold(body: Text('Details: ${weapon.name}'));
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

  group('WeaponsPage Widget Tests', () {
    testWidgets('dispatches FetchWeaponsEvent when page opens', (tester) async {
      await tester.pumpWidget(buildSubject());

      verify(() => mockWeaponsBloc.add(any(that: isA<FetchWeaponsEvent>())))
          .called(1);
    });

    testWidgets('shows loading indicator when state is Loading', (
      tester,
    ) async {
      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.loading());

      await tester.pumpWidget(buildSubject());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows weapon list when state is Success', (tester) async {
      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.success([tVandal, tOperator], []));

      await tester.pumpWidget(buildSubject());
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Vandal'), findsOneWidget);
      expect(find.text('Operator'), findsOneWidget);
    });

    testWidgets('shows empty message when no weapons exist', (tester) async {
      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.success([], []));

      await tester.pumpWidget(buildSubject());

      expect(
        find.text('There are no weapons in this category.'),
        findsOneWidget,
      );
    });

    testWidgets('shows ErrorViewWidget when state is Error', (tester) async {
      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.error('Network error'));

      await tester.pumpWidget(buildSubject());

      expect(find.byType(ErrorViewWidget), findsOneWidget);
      expect(find.text('Network error'), findsOneWidget);
    });

    testWidgets('dispatches FetchWeaponsEvent when retry is tapped', (
      tester,
    ) async {
      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.error('Network error'));

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      verify(() => mockWeaponsBloc.add(any(that: isA<FetchWeaponsEvent>())))
          .called(2);
    });

    testWidgets('filters weapons by selected category', (tester) async {
      when(() => mockWeaponsBloc.state).thenReturn(
        const WeaponsState.success([tVandal, tOperator, tClassic], []),
      );

      await tester.pumpWidget(buildSubject());
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Vandal'), findsOneWidget);
      expect(find.text('Operator'), findsOneWidget);
      expect(find.text('Classic'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Rifle'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Vandal'), findsOneWidget);
      expect(find.text('Operator'), findsNothing);
      expect(find.text('Classic'), findsNothing);
    });

    testWidgets('shows empty message when selected category has no weapons', (
      tester,
    ) async {
      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.success([tOperator], []));

      await tester.pumpWidget(buildSubject());
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.widgetWithText(FilterChip, 'Rifle'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(
        find.text('There are no weapons in this category.'),
        findsOneWidget,
      );
    });

    testWidgets('shows all weapons when All category is selected again', (
      tester,
    ) async {
      when(() => mockWeaponsBloc.state).thenReturn(
        const WeaponsState.success([tVandal, tOperator, tClassic], []),
      );

      await tester.pumpWidget(buildSubject());
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.widgetWithText(FilterChip, 'Rifle'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Operator'), findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Vandal'), findsOneWidget);
      expect(find.text('Operator'), findsOneWidget);
      expect(find.text('Classic'), findsOneWidget);
    });

    testWidgets('navigates to weapon details when a weapon is tapped', (
      tester,
    ) async {
      when(() => mockWeaponsBloc.state)
          .thenReturn(const WeaponsState.success([tVandal], []));

      await tester.pumpWidget(buildSubject());
      await tester.pump(const Duration(seconds: 2));

      final weaponCard = find
          .ancestor(
            of: find.text('Vandal'),
            matching: find.byType(GestureDetector),
          )
          .first;

      await tester.ensureVisible(weaponCard);
      await tester.pump();

      await tester.tap(weaponCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Details: Vandal'), findsOneWidget);
    });
  });
}
