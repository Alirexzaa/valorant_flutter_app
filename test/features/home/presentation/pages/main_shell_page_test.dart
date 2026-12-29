import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:new_block/features/home/presentation/pages/main_shell_page.dart';
import 'package:new_block/l10n/app_localizations.dart';

void main() {
  late GoRouter router;

  Widget buildBranchPage(String title) {
    return Scaffold(body: Center(child: Text(title)));
  }

  setUp(() {
    router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MainShellPage(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => buildBranchPage('Home Page'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/agents',
                  builder: (context, state) => buildBranchPage('Agents Page'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/weapons',
                  builder: (context, state) => buildBranchPage('Weapons Page'),
                  routes: [
                    GoRoute(
                      path: 'details',
                      builder: (context, state) =>
                          buildBranchPage('Weapon Details'),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/maps',
                  builder: (context, state) => buildBranchPage('Maps Page'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/favorites',
                  builder: (context, state) =>
                      buildBranchPage('Favorites Page'),
                ),
              ],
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
    return MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }

  group('MainShellPage Widget Tests', () {
    testWidgets('renders five navigation destinations', (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Agents'), findsOneWidget);
      expect(find.text('Weapons'), findsOneWidget);
      expect(find.text('Maps'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
    });

    testWidgets('displays the correct selected destination', (tester) async {
      router.go('/weapons');

      await tester.pumpWidget(buildSubject());

      final navigationBar = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );

      expect(navigationBar.selectedIndex, 2);
    });

    testWidgets('navigates to another branch when destination is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      await tester.tap(find.text('Agents'));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/agents');
      expect(find.text('Agents Page'), findsOneWidget);
    });

    testWidgets(
      'returns to branch initial location when current destination is tapped',
      (tester) async {
        router.go('/weapons/details');

        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        expect(
          router.routeInformationProvider.value.uri.path,
          '/weapons/details',
        );

        await tester.tap(find.text('Weapons'));
        await tester.pumpAndSettle();

        expect(router.routeInformationProvider.value.uri.path, '/weapons');
        expect(find.text('Weapons Page'), findsOneWidget);
      },
    );
  });
}
