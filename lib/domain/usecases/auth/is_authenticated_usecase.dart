import '../../repositories/auth_repository.dart';
import '../../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class IsAuthenticatedUseCase {
  IsAuthenticatedUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, bool>> call() async {
    return await _repository.isAuthenticated();
  }
}
