import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:new_block/core/app_router.dart';
import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_bloc.dart';
import 'package:new_block/features/auth/domain/entities/app_user.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_state.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_bloc.dart';
import 'package:new_block/l10n/app_localizations.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_bloc.dart';

import 'mocks/auth_bloc_mock.dart';

class AgentsBlocMock extends Mock implements AgentsBloc {}

class WeaponsBlocMock extends Mock implements WeaponsBloc {}

void main() {
  late AuthBlocMock authBloc;
  late AgentsBlocMock agentsBloc;
  late WeaponsBlocMock weaponsBloc;
  late GoRouterRefreshStream refreshStream;
  late GoRouter router;

  const testUser = AppUser(uid: 'test-uid', email: 'test@example.com');

  setUp(() {
    authBloc = AuthBlocMock();
    agentsBloc = AgentsBlocMock();
    weaponsBloc = WeaponsBlocMock();

    when(() => authBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => authBloc.state).thenReturn(const AuthState.checking());

    refreshStream = GoRouterRefreshStream(authBloc.stream);
    router = createAppRouter(authBloc, refreshStream);
  });

  tearDown(() {
    router.dispose();
    refreshStream.dispose();
  });

  Future<void> pumpRouter(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<AgentsBloc>.value(value: agentsBloc),
          BlocProvider<WeaponsBloc>.value(value: weaponsBloc),
          BlocProvider<LanguageCubit>(create: (_) => LanguageCubit()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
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
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  group('AppRouter authentication redirects', () {
    testWidgets('should show splash while auth is checking', (tester) async {
      when(() => authBloc.state).thenReturn(const AuthState.checking());

      await pumpRouter(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should redirect to login when auth is initial', (
      tester,
    ) async {
      when(() => authBloc.state).thenReturn(const AuthState.initial());

      await pumpRouter(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, '/login');
    });

    testWidgets('should redirect to dashboard when user is authenticated', (
      tester,
    ) async {
      when(() => authBloc.state).thenReturn(const AuthState.success(testUser));

      await pumpRouter(tester);

      expect(router.routeInformationProvider.value.uri.path, '/dashboard');
    });

    testWidgets('should redirect unauthenticated loading state to login', (
      tester,
    ) async {
      when(() => authBloc.state).thenReturn(const AuthState.loading());

      await pumpRouter(tester);

      expect(router.routeInformationProvider.value.uri.path, '/login');
    });

    testWidgets('should preserve authenticated user during loading', (
      tester,
    ) async {
      when(() => authBloc.state)
          .thenReturn(const AuthState.loading(user: testUser));

      await pumpRouter(tester);

      expect(router.routeInformationProvider.value.uri.path, '/dashboard');
    });

    testWidgets('should redirect unauthenticated error state to login', (
      tester,
    ) async {
      when(() => authBloc.state)
          .thenReturn(const AuthState.error('Authentication failed'));

      await pumpRouter(tester);

      expect(router.routeInformationProvider.value.uri.path, '/login');
    });

    testWidgets('should preserve authenticated user after auth error', (
      tester,
    ) async {
      when(() => authBloc.state)
          .thenReturn(const AuthState.error('Sign out failed', user: testUser));

      await pumpRouter(tester);

      expect(router.routeInformationProvider.value.uri.path, '/dashboard');
    });

    testWidgets('should redirect to login when auth changes to initial', (
      tester,
    ) async {
      final stateController = StreamController<AuthState>.broadcast();
      addTearDown(stateController.close);

      when(() => authBloc.stream).thenAnswer((_) => stateController.stream);

      when(() => authBloc.state).thenReturn(const AuthState.success(testUser));

      refreshStream.dispose();
      router.dispose();

      refreshStream = GoRouterRefreshStream(authBloc.stream);
      router = createAppRouter(authBloc, refreshStream);

      await pumpRouter(tester);

      expect(router.routeInformationProvider.value.uri.path, '/dashboard');

      when(() => authBloc.state).thenReturn(const AuthState.initial());

      stateController.add(const AuthState.initial());

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(router.routeInformationProvider.value.uri.path, '/login');
    });
  });
}
