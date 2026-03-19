import 'dart:async';

import 'package:auth_flow/core/error/failures.dart';
import 'package:auth_flow/core/usecases/usecase.dart';
import 'package:auth_flow/features/auth/domain/usecases/check_auth_usecase.dart';
import 'package:auth_flow/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:auth_flow/features/auth/domain/usecases/login_usecase.dart';
import 'package:auth_flow/features/auth/domain/usecases/logout_usecase.dart';
import 'package:auth_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:auth_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUsecase loginUsecase;
  final LogoutUsecase logoutUsecase;
  final GetCurrentUserUsecase getCurrentUserUsecase;
  final CheckAuthUsecase checkAuthUsecase;

  AuthBloc({
    required this.loginUsecase,
    required this.logoutUsecase,
    required this.getCurrentUserUsecase,
    required this.checkAuthUsecase,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await checkAuthUsecase(NoParams());

    await result.fold(
      (left) {
        emit(AuthUnAuthenticated());
      },
      (right) async {
        if (right) {
          final userResult = await getCurrentUserUsecase(NoParams());

          userResult.fold(
            (l) {
              emit(AuthUnAuthenticated());
            },
            (r) {
              if (r != null) {
                emit(AuthAuthenticated(userEntity: r));
              } else {
                emit(AuthUnAuthenticated());
              }
            },
          );
        } else {
          emit(AuthUnAuthenticated());
        }
      },
    );
  }

  Future _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await loginUsecase(
      LoginParams(email: event.email, password: event.password),
    );
    result.fold(
      (l) {
        String message = 'Auth error';
        if (l is InvalidCredentialsFailure) {
          message = 'Wrong email or password';
        } else if (l is ServerFailure) {
          message = 'Server Failure';
        }
        emit(AuthError(message: message));
      },
      (r) {
        emit(AuthAuthenticated(userEntity: r));
      },
    );
  }

  Future _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    final result = await logoutUsecase(NoParams());
    result.fold(
      (l) {
        emit(AuthError(message: 'Logout Error'));
      },
      (r) {
        emit(AuthUnAuthenticated());
      },
    );
  }
}
