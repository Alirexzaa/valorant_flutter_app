import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:fpdart/fpdart.dart';

import 'package:new_block/core/app_router.dart';
import 'package:new_block/core/injection_container.dart' as di;
import 'package:new_block/core/language_cubit.dart';

import 'package:new_block/features/auth/domain/entities/app_user.dart';
import 'package:new_block/features/auth/domain/repositories/auth_repository.dart';
import 'package:new_block/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/watch_auth_state_usecase.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_event.dart';
import 'package:new_block/features/auth/presentation/pages/auth_page.dart';

import 'package:new_block/core/errors/failures.dart';
import 'package:new_block/l10n/app_localizations.dart';

import 'package:new_block/features/agents/presentation/bloc/agents_bloc.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_event.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_state.dart';
import 'package:new_block/features/agents/presentation/pages/agents_page.dart';

import 'package:new_block/features/weapons/presentation/bloc/weapons_bloc.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_event.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_state.dart';
import 'package:new_block/features/weapons/presentation/pages/weapons_page.dart';

import 'package:new_block/features/maps/presentation/bloc/maps_bloc.dart';
import 'package:new_block/features/maps/presentation/bloc/maps_event.dart';
import 'package:new_block/features/maps/presentation/bloc/maps_state.dart';
import 'package:new_block/features/maps/presentation/pages/maps_page.dart';

import 'package:new_block/features/home/presentation/pages/dashboard_page.dart';
import 'package:new_block/features/favorites/presentation/pages/favorites_page.dart';

class FakeAuthRepository implements AuthRepository {
  final StreamController<AppUser?> controller =
      StreamController<AppUser?>.broadcast(sync: true);

  final AppUser testUser = const AppUser(
    uid: 'integration-test-user',
    email: 'test@example.com',
  );

  @override
  Stream<AppUser?> authStateChanges() => controller.stream;

  @override
  Future<Either<Failure, AppUser>> signIn(String email, String password) async {
    controller.add(testUser);
    return Right(testUser);
  }

  @override
  Future<Either<Failure, AppUser>> signUp(String email, String password) async {
    controller.add(testUser);
    return Right(testUser);
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    controller.add(null);
    return const Right(null);
  }
}

class MockAgentsBloc extends MockBloc<AgentsEvent, AgentsState>
    implements AgentsBloc {}

class MockWeaponsBloc extends MockBloc<WeaponsEvent, WeaponsState>
    implements WeaponsBloc {}

class MockMapsBloc extends MockBloc<MapsEvent, MapsState> implements MapsBloc {}

class FakeAuthEvent extends Fake implements AuthEvent {}

class FakeAgentsEvent extends Fake implements AgentsEvent {}

class FakeWeaponsEvent extends Fake implements WeaponsEvent {}

class FakeMapsEvent extends Fake implements MapsEvent {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
    registerFallbackValue(FakeAgentsEvent());
    registerFallbackValue(FakeWeaponsEvent());
    registerFallbackValue(FakeMapsEvent());
  });

  testWidgets('complete app flow: login, navigate tabs and logout', (
    tester,
  ) async {
    await di.sl.reset();

    final repository = FakeAuthRepository();

    final agentsBloc = MockAgentsBloc();
    final weaponsBloc = MockWeaponsBloc();
    final mapsBloc = MockMapsBloc();

    when(() => agentsBloc.state).thenReturn(const AgentsState.success([], []));
    when(() => agentsBloc.stream)
        .thenAnswer((_) => const Stream<AgentsState>.empty());
    when(() => agentsBloc.add(any())).thenReturn(null);

    when(() => weaponsBloc.state)
        .thenReturn(const WeaponsState.success([], []));
    when(() => weaponsBloc.stream)
        .thenAnswer((_) => const Stream<WeaponsState>.empty());
    when(() => weaponsBloc.add(any())).thenReturn(null);

    when(() => mapsBloc.state).thenReturn(const MapsState.initial());
    when(() => mapsBloc.stream)
        .thenAnswer((_) => const Stream<MapsState>.empty());
    when(() => mapsBloc.add(any())).thenReturn(null);

    di.sl.registerFactory<MapsBloc>(() => mapsBloc);

    final authBloc = AuthBloc(
      signInUseCase: SignInUseCase(repository),
      signUpUseCase: SignUpUseCase(repository),
      signOutUseCase: SignOutUseCase(repository),
      watchAuthStateUseCase: WatchAuthStateUseCase(repository),
    );

    final languageCubit = LanguageCubit();
    final authRefresh = GoRouterRefreshStream(authBloc.stream);
    final router = createAppRouter(authBloc, authRefresh);

    addTearDown(() async {
      router.dispose();
      authRefresh.dispose();
      await authBloc.close();
      await languageCubit.close();
      await repository.controller.close();
      await di.sl.reset();
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<AgentsBloc>.value(value: agentsBloc),
          BlocProvider<WeaponsBloc>.value(value: weaponsBloc),
          BlocProvider<LanguageCubit>.value(value: languageCubit),
        ],
        child: BlocBuilder<LanguageCubit, String>(
          builder: (context, languageCode) {
            return MaterialApp.router(
              title: 'Valorant App',
              debugShowCheckedModeBanner: false,
              theme: ThemeData.dark(useMaterial3: true)
                  .copyWith(scaffoldBackgroundColor: const Color(0xFF0F1923)),
              routerConfig: router,
              locale: Locale(languageCode.split('-')[0]),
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
            );
          },
        ),
      ),
    );

    // Start with an unauthenticated user.
    repository.controller.add(null);

    await tester.pumpAndSettle();

    // Verify login page.
    expect(find.byType(AuthPage), findsOneWidget);

    // Enter credentials.
    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'test@example.com',
    );

    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'password123',
    );

    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    // Verify successful login.
    expect(find.byType(DashboardPage), findsOneWidget);

    // Navigate through all five tabs.
    // Navigate to Agents.
    await tester.tap(find.byKey(const Key('navigation_agents_tab')));
    await tester.pumpAndSettle();
    expect(find.byType(AgentsPage), findsOneWidget);

    // Navigate to Weapons.
    await tester.tap(find.byKey(const Key('navigation_weapons_tab')));
    await tester.pumpAndSettle();
    expect(find.byType(WeaponsPage), findsOneWidget);

    // Navigate to Maps.
    await tester.tap(find.byKey(const Key('navigation_maps_tab')));
    await tester.pumpAndSettle();
    expect(find.byType(MapsPage), findsOneWidget);

    // Navigate to Favorites.
    await tester.tap(find.byKey(const Key('navigation_favorites_tab')));
    await tester.pumpAndSettle();
    expect(find.byType(FavoritesPage), findsOneWidget);

    // Return to dashboard.
    await tester.tap(find.byKey(const Key('navigation_home_tab')));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.byType(DashboardPage), findsOneWidget);

    // Logout.
    await tester.tap(find.byKey(const Key('dashboard_logout_button')));
    await tester.pumpAndSettle();

    // Verify redirect to login.
    expect(find.byType(AuthPage), findsOneWidget);
  });
}
