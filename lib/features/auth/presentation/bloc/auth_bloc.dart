import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_block/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/watch_auth_state_usecase.dart';

import 'package:new_block/features/auth/presentation/bloc/auth_event.dart';
import 'package:new_block/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUseCase signInUseCase;
  final SignUpUseCase signUpUseCase;
  final SignOutUseCase signOutUseCase;
  final WatchAuthStateUseCase watchAuthStateUseCase;

  AuthBloc({
    required this.signInUseCase,
    required this.signUpUseCase,
    required this.signOutUseCase,
    required this.watchAuthStateUseCase,
  }) : super(const AuthState.checking()) {
    on<AuthSubscriptionRequested>((event, emit) async {
      emit(const AuthState.checking());

      await emit.forEach(
        watchAuthStateUseCase(),
        onData: (user) {
          if (user == null) {
            return const AuthState.initial();
          }

          return AuthState.success(user);
        },
        onError: (error, stackTrace) {
          return const AuthState.error(
            'Failed to monitor authentication state',
          );
        },
      );
    });

    on<SignInRequested>((event, emit) async {
      emit(const AuthState.loading());

      final result = await signInUseCase(event.email, event.password);

      result.fold((failure) => emit(AuthState.error(failure.message)), (_) {});
    });

    on<SignUpRequested>((event, emit) async {
      emit(const AuthState.loading());

      final result = await signUpUseCase(event.email, event.password);

      result.fold((failure) => emit(AuthState.error(failure.message)), (_) {});
    });

    on<SignOutRequested>((event, emit) async {
      final currentUser = switch (state) {
        AuthSuccess(:final user) => user,
        AuthLoading(:final user) => user,
        AuthError(:final user) => user,
        _ => null,
      };

      emit(AuthState.loading(user: currentUser));

      final result = await signOutUseCase();

      result.fold(
        (failure) => emit(AuthState.error(failure.message, user: currentUser)),
        (_) {},
      );
    });

    add(const AuthSubscriptionRequested());
  }
}
