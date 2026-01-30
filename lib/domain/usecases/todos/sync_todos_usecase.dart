import '../../entities/todo.dart';
import '../../entities/paginated_result.dart';
import '../../repositories/todos_repository.dart';
import '../../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class SyncTodosUseCase {
  SyncTodosUseCase(this._repository);

  final TodosRepository _repository;

  Future<Either<Failure, PaginatedResult<Todo>>> call({
    required int limit,
    required int skip,
  }) async {
    return await _repository.syncTodos(limit: limit, skip: skip);
  }
}
