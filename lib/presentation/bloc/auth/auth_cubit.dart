import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/auth/login_usecase.dart';
import '../../../domain/usecases/auth/logout_usecase.dart';
import '../../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../../domain/usecases/auth/is_authenticated_usecase.dart';
import '../../../core/errors/failures.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._loginUseCase,
    this._logoutUseCase,
    this._getCurrentUserUseCase,
    this._isAuthenticatedUseCase,
  ) : super(const AuthInitial()) {
    checkAuthStatus();
  }

  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final IsAuthenticatedUseCase _isAuthenticatedUseCase;

  Future<void> checkAuthStatus() async {
    final result = await _isAuthenticatedUseCase();
    result.fold(
      (failure) => emit(const AuthUnauthenticated()),
      (isAuthenticated) async {
        if (isAuthenticated) {
          final userResult = await _getCurrentUserUseCase();
          userResult.fold(
            (failure) => emit(const AuthUnauthenticated()),
            (user) {
              if (user != null) {
                emit(AuthAuthenticated(user));
              } else {
                emit(const AuthUnauthenticated());
              }
            },
          );
        } else {
          emit(const AuthUnauthenticated());
        }
      },
    );
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(const AuthLoading());
    final result = await _loginUseCase(
      username: username,
      password: password,
    );
    result.fold(
      (failure) => emit(AuthError(_mapFailureToMessage(failure))),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> logout() async {
    emit(const AuthLoading());
    final result = await _logoutUseCase();
    result.fold(
      (failure) => emit(AuthError(_mapFailureToMessage(failure))),
      (_) => emit(const AuthUnauthenticated()),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case NetworkFailure _:
        return failure.message ?? 'Network error occurred';
      case AuthFailure _:
        return failure.message ?? 'Authentication failed';
      case ValidationFailure _:
        return failure.message ?? 'Validation failed';
      case ServerFailure _:
        return failure.message ?? 'Server error occurred';
      default:
        return failure.message ?? 'An unknown error occurred';
    }
  }
}
