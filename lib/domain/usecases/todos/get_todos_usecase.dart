import '../../entities/todo.dart';
import '../../entities/paginated_result.dart';
import '../../repositories/todos_repository.dart';
import '../../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class GetTodosUseCase {
  GetTodosUseCase(this._repository);

  final TodosRepository _repository;

  Future<Either<Failure, PaginatedResult<Todo>>> call({
    required int limit,
    required int skip,
  }) async {
    return await _repository.getTodos(limit: limit, skip: skip);
  }
}
