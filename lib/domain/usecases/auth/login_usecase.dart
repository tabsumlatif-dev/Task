import '../../../core/errors/exceptions.dart';
import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures.dart';
import '../../../core/validators/validators.dart';
import 'package:dartz/dartz.dart';

class LoginUseCase {
  LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, User>> call({
    required String username,
    required String password,
  }) async {
    try {
      // Validate inputs
      Validators.validateUsername(username);
      Validators.validatePassword(password);

      return await _repository.login(
        username: username,
        password: password,
      );
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message));
    }
  }
}
