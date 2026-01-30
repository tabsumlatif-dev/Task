import '../entities/user.dart';
import '../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

abstract class AuthRepository {
  /// Login with username and password
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  });

  /// Logout current user
  Future<Either<Failure, void>> logout();

  /// Get current authenticated user
  Future<Either<Failure, User?>> getCurrentUser();

  /// Check if user is authenticated
  Future<Either<Failure, bool>> isAuthenticated();
}
