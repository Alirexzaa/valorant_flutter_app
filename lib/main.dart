import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:new_block/l10n/app_localizations.dart';
import 'package:new_block/core/language_cubit.dart';
import 'package:new_block/core/injection_container.dart' as di;
import 'package:new_block/core/app_router.dart';
import 'package:new_block/firebase_options.dart';

import 'package:new_block/features/agents/presentation/bloc/agents_bloc.dart';
import 'package:new_block/features/agents/presentation/bloc/agents_event.dart'
    as agents;

import 'package:new_block/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_state.dart';

import 'package:new_block/features/weapons/presentation/bloc/weapons_bloc.dart';
import 'package:new_block/features/weapons/presentation/bloc/weapons_event.dart'
    as weapons;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouterRefreshStream _authRefresh;
  late final AuthBloc _authBloc;
  late final GoRouter _appRouter;

  @override
  void initState() {
    super.initState();

    _authBloc = di.sl<AuthBloc>();
    _authRefresh = GoRouterRefreshStream(_authBloc.stream);
    _appRouter = createAppRouter(_authBloc, _authRefresh);
  }

  @override
  void dispose() {
    _appRouter.dispose();
    _authRefresh.dispose();
    _authBloc.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AgentsBloc>(create: (_) => di.sl<AgentsBloc>()),
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<WeaponsBloc>(create: (_) => di.sl<WeaponsBloc>()),
        BlocProvider<LanguageCubit>(create: (_) => di.sl<LanguageCubit>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              String? userId;

              if (state is AuthSuccess) {
                userId = state.user.uid;
              } else if (state is AuthInitial) {
                userId = null;
              } else {
                return;
              }

              context.read<AgentsBloc>().add(
                agents.AuthUserChangedEvent(userId),
              );

              context.read<WeaponsBloc>().add(
                weapons.AuthUserChangedEvent(userId),
              );
            },
          ),
        ],
        child: BlocBuilder<LanguageCubit, String>(
          builder: (context, languageCode) {
            final locale = Locale(languageCode.split('-')[0]);

            return MaterialApp.router(
              title: 'Valorant App',
              debugShowCheckedModeBanner: false,
              theme: ThemeData.dark(useMaterial3: true)
                  .copyWith(scaffoldBackgroundColor: const Color(0xFF0F1923)),
              routerConfig: _appRouter,
              locale: locale,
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
  }
}
