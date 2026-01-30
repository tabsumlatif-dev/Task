import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/exceptions.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../datasources/local/secure_storage_datasource.dart';
import 'package:dartz/dartz.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDataSource,
    this._secureStorageDataSource,
  );

  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageDataSource _secureStorageDataSource;

  @override
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _remoteDataSource.login(
        username: username,
        password: password,
      );

      // Save token and user id securely
      await _secureStorageDataSource.saveAuthToken(response.token);
      await _secureStorageDataSource.saveUserId(response.id);

      return Right(response.toUserDto().toEntity());
    } on AppException catch (e) {
      if (e is NetworkException) {
        return Left(NetworkFailure(message: e.message));
      } else if (e is ServerException) {
        return Left(ServerFailure(message: e.message));
      } else if (e is AuthException) {
        return Left(AuthFailure(message: e.message));
      }
      return Left(UnknownFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _secureStorageDataSource.clearAll();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final token = await _secureStorageDataSource.getAuthToken();
      final userId = await _secureStorageDataSource.getUserId();

      if (token == null || userId == null) {
        return const Right(null);
      }

      // In a real app, you might fetch user details from API
      // For now, return a basic user entity
      return Right(
        User(
          id: userId,
          username: 'user_$userId', // Placeholder
        ),
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isAuthenticated() async {
    try {
      final token = await _secureStorageDataSource.getAuthToken();
      return Right(token != null);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
