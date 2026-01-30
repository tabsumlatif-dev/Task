import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:tabassum_task/data/repositories/auth_repository_impl.dart';
import 'package:tabassum_task/data/datasources/remote/auth_remote_datasource.dart';
import 'package:tabassum_task/data/datasources/local/secure_storage_datasource.dart';
import 'package:tabassum_task/data/models/login_response_dto.dart';
import 'package:tabassum_task/domain/entities/user.dart';
import 'package:tabassum_task/core/errors/failures.dart';
import 'package:tabassum_task/core/errors/exceptions.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}
class MockSecureStorageDataSource extends Mock implements SecureStorageDataSource {}

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockSecureStorageDataSource mockSecureStorageDataSource;

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockSecureStorageDataSource = MockSecureStorageDataSource();
    repository = AuthRepositoryImpl(
      mockRemoteDataSource,
      mockSecureStorageDataSource,
    );
  });

  const tUsername = 'testuser';
  const tPassword = 'password123';
  const tLoginResponse = LoginResponseDto(
    id: 1,
    username: 'testuser',
    accessToken: 'test_token',
    email: 'test@example.com',
  );
  const tUser = User(id: 1, username: 'testuser', email: 'test@example.com');

  group('login', () {
    test('should return User when login succeeds', () async {
      // arrange
      when(() => mockRemoteDataSource.login(
            username: tUsername,
            password: tPassword,
          )).thenAnswer((_) async => tLoginResponse);
      when(() => mockSecureStorageDataSource.saveAuthToken(any()))
          .thenAnswer((_) async => {});
      when(() => mockSecureStorageDataSource.saveUserId(any()))
          .thenAnswer((_) async => {});

      // act
      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      // assert
      expect(result, const Right(tUser));
      verify(() => mockRemoteDataSource.login(
            username: tUsername,
            password: tPassword,
          )).called(1);
      verify(() => mockSecureStorageDataSource.saveAuthToken('test_token')).called(1);
      verify(() => mockSecureStorageDataSource.saveUserId(1)).called(1);
    });

    test('should return NetworkFailure when network error occurs', () async {
      // arrange
      when(() => mockRemoteDataSource.login(
            username: tUsername,
            password: tPassword,
          )).thenThrow(const NetworkException(message: 'Network error'));

      // act
      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      // assert - repository returns Either<Failure, User>
      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<NetworkFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('should return AuthFailure when auth error occurs', () async {
      // arrange
      when(() => mockRemoteDataSource.login(
            username: tUsername,
            password: tPassword,
          )).thenThrow(const AuthException(message: 'Invalid credentials'));

      // act
      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      // assert - repository returns Either<Failure, User>
      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<AuthFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('logout', () {
    test('should return void when logout succeeds', () async {
      // arrange
      when(() => mockSecureStorageDataSource.clearAll())
          .thenAnswer((_) async => {});

      // act
      final result = await repository.logout();

      // assert
      expect(result, const Right(null));
      verify(() => mockSecureStorageDataSource.clearAll()).called(1);
    });

    test('should return CacheFailure when cache error occurs', () async {
      // arrange
      when(() => mockSecureStorageDataSource.clearAll())
          .thenThrow(const CacheException(message: 'Cache error'));

      // act
      final result = await repository.logout();

      // assert - repository returns Either<Failure, void>
      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<CacheFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('getCurrentUser', () {
    test('should return User when token exists', () async {
      // arrange
      when(() => mockSecureStorageDataSource.getAuthToken())
          .thenAnswer((_) async => 'test_token');
      when(() => mockSecureStorageDataSource.getUserId())
          .thenAnswer((_) async => 1);

      // act
      final result = await repository.getCurrentUser();

      // assert
      expect(result, isA<Right<Failure, User?>>());
      verify(() => mockSecureStorageDataSource.getAuthToken()).called(1);
      verify(() => mockSecureStorageDataSource.getUserId()).called(1);
    });

    test('should return null when no token exists', () async {
      // arrange - both must return null so getCurrentUser returns Right(null)
      when(() => mockSecureStorageDataSource.getAuthToken())
          .thenAnswer((_) async => null);
      when(() => mockSecureStorageDataSource.getUserId())
          .thenAnswer((_) async => null);

      // act
      final result = await repository.getCurrentUser();

      // assert
      expect(result, const Right(null));
    });
  });

  group('isAuthenticated', () {
    test('should return true when token exists', () async {
      // arrange
      when(() => mockSecureStorageDataSource.getAuthToken())
          .thenAnswer((_) async => 'test_token');

      // act
      final result = await repository.isAuthenticated();

      // assert
      expect(result, const Right(true));
    });

    test('should return false when no token exists', () async {
      // arrange
      when(() => mockSecureStorageDataSource.getAuthToken())
          .thenAnswer((_) async => null);

      // act
      final result = await repository.isAuthenticated();

      // assert
      expect(result, const Right(false));
    });
  });
}
