import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:new_block/core/injection_container.dart';
import 'package:new_block/core/widgets/error_view_widget.dart';
import 'package:new_block/core/widgets/shimmer_loading_widget.dart';
import 'package:new_block/features/maps/domain/entities/map.dart';
import 'package:new_block/features/maps/presentation/bloc/maps_bloc.dart';
import 'package:new_block/features/maps/presentation/bloc/maps_event.dart';
import 'package:new_block/features/maps/presentation/bloc/maps_state.dart';
import 'package:new_block/features/maps/presentation/pages/maps_page.dart';

class MockMapsBloc extends MockBloc<MapsEvent, MapsState> implements MapsBloc {}

class FakeMapsEvent extends Fake implements MapsEvent {}

const tAscent = ValorantMap(
  id: '1',
  name: 'Ascent',
  imageUrl: 'https://example.com/ascent.png',
  splashUrl: 'https://example.com/ascent-splash.png',
  tacticalMapUrl: 'https://example.com/ascent-map.png',
  coordinates: 'A',
  callouts: [],
);

const tBind = ValorantMap(
  id: '2',
  name: 'Bind',
  imageUrl: 'https://example.com/bind.png',
  splashUrl: 'https://example.com/bind-splash.png',
  tacticalMapUrl: 'https://example.com/bind-map.png',
  coordinates: 'B',
  callouts: [],
);

void main() {
  late MockMapsBloc mockMapsBloc;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(FakeMapsEvent());
  });

  setUp(() async {
    await sl.reset();

    mockMapsBloc = MockMapsBloc();

    when(() => mockMapsBloc.stream)
        .thenAnswer((_) => const Stream<MapsState>.empty());

    when(() => mockMapsBloc.state).thenReturn(const MapsState.initial());

    when(() => mockMapsBloc.add(any())).thenReturn(null);

    when(() => mockMapsBloc.close()).thenAnswer((_) async {});

    sl.registerFactory<MapsBloc>(() => mockMapsBloc);

    router = GoRouter(
      initialLocation: '/maps',
      routes: [
        GoRoute(
          path: '/maps',
          builder: (context, state) => const MapsPage(),
          routes: [
            GoRoute(
              path: 'details',
              builder: (context, state) {
                final map = state.extra as ValorantMap;

                return Scaffold(body: Text('Details: ${map.name}'));
              },
            ),
          ],
        ),
      ],
    );
  });

  tearDown(() async {
    router.dispose();
    await sl.reset();
  });

  Widget buildSubject() {
    return MaterialApp.router(routerConfig: router);
  }

  group('MapsPage Widget Tests', () {
    testWidgets('dispatches FetchMapsEvent when page opens', (tester) async {
      await tester.pumpWidget(buildSubject());

      verify(() => mockMapsBloc.add(any(that: isA<FetchMapsEvent>())))
          .called(1);
    });

    testWidgets('shows shimmer when state is Loading', (tester) async {
      when(() => mockMapsBloc.state).thenReturn(const MapsState.loading());

      await tester.pumpWidget(buildSubject());

      expect(find.byType(ShimmerLoadingWidget), findsOneWidget);
    });

    testWidgets('shows map grid when state is Success', (tester) async {
      when(() => mockMapsBloc.state)
          .thenReturn(const MapsState.success([tAscent, tBind]));

      await tester.pumpWidget(buildSubject());
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Valorant Maps'), findsOneWidget);
      expect(find.text('Ascent'), findsOneWidget);
      expect(find.text('Bind'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('shows ErrorViewWidget when state is Error', (tester) async {
      when(() => mockMapsBloc.state)
          .thenReturn(const MapsState.error('Network error'));

      await tester.pumpWidget(buildSubject());

      expect(find.byType(ErrorViewWidget), findsOneWidget);
      expect(find.text('Network error'), findsOneWidget);
    });

    testWidgets('dispatches FetchMapsEvent when retry is tapped', (
      tester,
    ) async {
      when(() => mockMapsBloc.state)
          .thenReturn(const MapsState.error('Network error'));

      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      verify(() => mockMapsBloc.add(any(that: isA<FetchMapsEvent>())))
          .called(2);
    });

    testWidgets('navigates to map details when a map is tapped', (
      tester,
    ) async {
      when(() => mockMapsBloc.state)
          .thenReturn(const MapsState.success([tAscent]));

      await tester.pumpWidget(buildSubject());
      await tester.pump(const Duration(seconds: 2));

      final mapCard = find
          .ancestor(
            of: find.text('Ascent'),
            matching: find.byType(GestureDetector),
          )
          .first;

      await tester.ensureVisible(mapCard);
      await tester.pump();

      await tester.tap(mapCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Details: Ascent'), findsOneWidget);
    });
  });
}
