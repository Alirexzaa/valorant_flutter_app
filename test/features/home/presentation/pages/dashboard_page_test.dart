import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_bloc.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_event.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_state.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_event.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_state.dart';
import 'package:new_block/features/home/presentation/pages/dashboard_page.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_bloc.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_event.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_state.dart';
import 'package:new_block/l10n/app_localizations.dart';

class AuthBlocMock extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class AgentsBlocMock extends MockBloc<AgentsEvent, AgentsState>
    implements AgentsBloc {}

class WeaponsBlocMock extends MockBloc<WeaponsEvent, WeaponsState>
    implements WeaponsBloc {}

class LanguageCubitMock extends MockCubit<String> implements LanguageCubit {}

class FakeAuthEvent extends Fake implements AuthEvent {}

class FakeAgentsEvent extends Fake implements AgentsEvent {}

class FakeWeaponsEvent extends Fake implements WeaponsEvent {}

class DashboardRouteMock extends Mock {}

void main() {
  late AuthBlocMock authBloc;
  late AgentsBlocMock agentsBloc;
  late WeaponsBlocMock weaponsBloc;
  late LanguageCubitMock languageCubit;
  late GoRouter router;

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
    registerFallbackValue(FakeAgentsEvent());
    registerFallbackValue(FakeWeaponsEvent());
  });

  setUp(() {
    authBloc = AuthBlocMock();
    agentsBloc = AgentsBlocMock();
    weaponsBloc = WeaponsBlocMock();
    languageCubit = LanguageCubitMock();

    when(() => authBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => authBloc.state).thenReturn(const AuthState.initial());

    when(() => agentsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => agentsBloc.state).thenReturn(const AgentsState.initial());

    when(() => weaponsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => weaponsBloc.state).thenReturn(const WeaponsState.initial());

    when(() => languageCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => languageCubit.state).thenReturn('en-US');

    when(() => authBloc.add(any())).thenReturn(null);
    when(() => agentsBloc.add(any())).thenReturn(null);
    when(() => weaponsBloc.add(any())).thenReturn(null);

    router = GoRouter(
      initialLocation: '/dashboard',
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardPage(),
        ),
        GoRoute(
          path: '/agents',
          builder: (context, state) =>
              const Scaffold(body: Text('Agents Route')),
        ),
        GoRoute(
          path: '/weapons',
          builder: (context, state) =>
              const Scaffold(body: Text('Weapons Route')),
        ),
      ],
    );
  });

  tearDown(() {
    router.dispose();
  });

  Widget buildSubject() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<AgentsBloc>.value(value: agentsBloc),
        BlocProvider<WeaponsBloc>.value(value: weaponsBloc),
        BlocProvider<LanguageCubit>.value(value: languageCubit),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  group('DashboardPage Widget Tests', () {
    testWidgets('renders dashboard content', (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byIcon(Icons.sports_esports), findsOneWidget);
      expect(find.byIcon(Icons.language), findsOneWidget);
      expect(find.byIcon(Icons.logout), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNWidgets(2));
    });

    testWidgets('dispatches SignOutRequested when logout is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byIcon(Icons.logout));
      await tester.pump();

      verify(() => authBloc.add(any(that: isA<SignOutRequested>()))).called(1);
    });

    testWidgets('navigates to agents route when agents button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byIcon(Icons.people));
      await tester.pumpAndSettle();

      expect(find.text('Agents Route'), findsOneWidget);
    });

    testWidgets('navigates to weapons route when weapons button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byIcon(Icons.gps_fixed));
      await tester.pumpAndSettle();

      expect(find.text('Weapons Route'), findsOneWidget);
    });

    testWidgets('dispatches fetch events when language changes', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.byIcon(Icons.language));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Deutsch'));
      await tester.pump();

      verify(() => languageCubit.changeLanguage('de-DE')).called(1);

      verify(() => agentsBloc.add(any(that: isA<FetchAgentsEvent>())))
          .called(1);

      verify(() => weaponsBloc.add(any(that: isA<FetchWeaponsEvent>())))
          .called(1);
    });
  });
}
