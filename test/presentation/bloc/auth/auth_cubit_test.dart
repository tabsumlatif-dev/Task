import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:tabassum_task/presentation/bloc/auth/auth_cubit.dart';
import 'package:tabassum_task/presentation/bloc/auth/auth_state.dart';
import 'package:tabassum_task/domain/usecases/auth/login_usecase.dart';
import 'package:tabassum_task/domain/usecases/auth/logout_usecase.dart';
import 'package:tabassum_task/domain/usecases/auth/get_current_user_usecase.dart';
import 'package:tabassum_task/domain/usecases/auth/is_authenticated_usecase.dart';
import 'package:tabassum_task/domain/entities/user.dart';
import 'package:tabassum_task/core/errors/failures.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}
class MockLogoutUseCase extends Mock implements LogoutUseCase {}
class MockGetCurrentUserUseCase extends Mock implements GetCurrentUserUseCase {}
class MockIsAuthenticatedUseCase extends Mock implements IsAuthenticatedUseCase {}

void main() {
  late AuthCubit cubit;
  late MockLoginUseCase mockLoginUseCase;
  late MockLogoutUseCase mockLogoutUseCase;
  late MockGetCurrentUserUseCase mockGetCurrentUserUseCase;
  late MockIsAuthenticatedUseCase mockIsAuthenticatedUseCase;

  const tUsername = 'testuser';
  const tPassword = 'password123';
  const tUser = User(id: 1, username: 'testuser');

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    mockGetCurrentUserUseCase = MockGetCurrentUserUseCase();
    mockIsAuthenticatedUseCase = MockIsAuthenticatedUseCase();
    // Stub so AuthCubit constructor's checkAuthStatus() gets a valid response
    when(() => mockIsAuthenticatedUseCase())
        .thenAnswer((_) async => const Right(false));
    cubit = AuthCubit(
      mockLoginUseCase,
      mockLogoutUseCase,
      mockGetCurrentUserUseCase,
      mockIsAuthenticatedUseCase,
    );
  });

  tearDown(() {
    cubit.close();
  });

  blocTest<AuthCubit, AuthState>(
    'emits AuthUnauthenticated when not authenticated',
    build: () => AuthCubit(
      mockLoginUseCase,
      mockLogoutUseCase,
      mockGetCurrentUserUseCase,
      mockIsAuthenticatedUseCase,
    ),
    setUp: () {
      when(() => mockIsAuthenticatedUseCase())
          .thenAnswer((_) async => const Right(false));
    },
    expect: () => [isA<AuthUnauthenticated>()],
  );

  blocTest<AuthCubit, AuthState>(
    'emits [AuthLoading, AuthAuthenticated] when login succeeds',
    setUp: () {
      when(() => mockIsAuthenticatedUseCase())
          .thenAnswer((_) async => const Right(false));
      when(() => mockLoginUseCase(
            username: tUsername,
            password: tPassword,
          )).thenAnswer((_) async => const Right(tUser));
    },
    build: () => AuthCubit(
      mockLoginUseCase,
      mockLogoutUseCase,
      mockGetCurrentUserUseCase,
      mockIsAuthenticatedUseCase,
    ),
    act: (cubit) => cubit.login(username: tUsername, password: tPassword),
    expect: () => [
      isA<AuthLoading>(),
      isA<AuthUnauthenticated>(), // checkAuthStatus completes after login started
      isA<AuthAuthenticated>(),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'emits [AuthLoading, AuthError] when login fails',
    setUp: () {
      when(() => mockIsAuthenticatedUseCase())
          .thenAnswer((_) async => const Right(false));
      when(() => mockLoginUseCase(
            username: tUsername,
            password: tPassword,
          )).thenAnswer((_) async => const Left(AuthFailure(message: 'Invalid credentials')));
    },
    build: () => AuthCubit(
      mockLoginUseCase,
      mockLogoutUseCase,
      mockGetCurrentUserUseCase,
      mockIsAuthenticatedUseCase,
    ),
    act: (cubit) => cubit.login(username: tUsername, password: tPassword),
    expect: () => [
      isA<AuthLoading>(),
      isA<AuthUnauthenticated>(),
      isA<AuthError>(),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'emits [AuthLoading, AuthUnauthenticated] when logout succeeds',
    setUp: () {
      when(() => mockIsAuthenticatedUseCase())
          .thenAnswer((_) async => const Right(false));
      when(() => mockLogoutUseCase())
          .thenAnswer((_) async => const Right(null));
    },
    build: () => AuthCubit(
      mockLoginUseCase,
      mockLogoutUseCase,
      mockGetCurrentUserUseCase,
      mockIsAuthenticatedUseCase,
    ),
    act: (cubit) => cubit.logout(),
    expect: () => [
      isA<AuthLoading>(),
      isA<AuthUnauthenticated>(),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'emits AuthAuthenticated when user is already authenticated',
    setUp: () {
      when(() => mockIsAuthenticatedUseCase())
          .thenAnswer((_) async => const Right(true));
      when(() => mockGetCurrentUserUseCase())
          .thenAnswer((_) async => const Right(tUser));
    },
    build: () => AuthCubit(
      mockLoginUseCase,
      mockLogoutUseCase,
      mockGetCurrentUserUseCase,
      mockIsAuthenticatedUseCase,
    ),
    expect: () => [
      isA<AuthAuthenticated>(),
    ],
  );
}
