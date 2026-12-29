import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:new_block/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_event.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_state.dart';
import 'package:new_block/features/auth/presentation/pages/auth_page.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class FakeAuthEvent extends Fake implements AuthEvent {}

void main() {
  late MockAuthBloc mockAuthBloc;

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
  });

  setUp(() {
    mockAuthBloc = MockAuthBloc();

    when(() => mockAuthBloc.stream)
        .thenAnswer((_) => const Stream<AuthState>.empty());

    when(() => mockAuthBloc.state).thenReturn(const AuthState.initial());

    when(() => mockAuthBloc.add(any())).thenReturn(null);
  });

  Widget buildSubject() {
    return MaterialApp(
      home: BlocProvider<AuthBloc>.value(
        value: mockAuthBloc,
        child: const AuthPage(),
      ),
    );
  }

  group('AuthPage Widget Tests', () {
    testWidgets('renders email and password fields', (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('dispatches SignInRequested with entered credentials', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      await tester.enterText(find.byType(TextField).at(0), 'test@example.com');

      await tester.enterText(find.byType(TextField).at(1), 'password123');

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      verify(
        () => mockAuthBloc.add(
          any(
            that: isA<SignInRequested>()
                .having((event) => event.email, 'email', 'test@example.com')
                .having((event) => event.password, 'password', 'password123'),
          ),
        ),
      ).called(1);
    });

    testWidgets('dispatches SignUpRequested when sign up is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());

      await tester.enterText(find.byType(TextField).at(0), 'new@example.com');

      await tester.enterText(find.byType(TextField).at(1), 'password123');

      await tester.tap(find.byType(TextButton));
      await tester.pump();

      verify(
        () => mockAuthBloc.add(
          any(
            that: isA<SignUpRequested>()
                .having((event) => event.email, 'email', 'new@example.com')
                .having((event) => event.password, 'password', 'password123'),
          ),
        ),
      ).called(1);
    });

    testWidgets('shows CircularProgressIndicator when loading', (tester) async {
      when(() => mockAuthBloc.state).thenReturn(const AuthState.loading());

      await tester.pumpWidget(buildSubject());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('shows SnackBar when authentication fails', (tester) async {
      when(() => mockAuthBloc.stream).thenAnswer(
        (_) => Stream.value(const AuthState.error('Invalid credentials')),
      );

      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Invalid credentials'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}
