import '../../entities/todo.dart';
import '../../repositories/todos_repository.dart';
import '../../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class GetCachedTodosUseCase {
  GetCachedTodosUseCase(this._repository);

  final TodosRepository _repository;

  Future<Either<Failure, List<Todo>>> call() async {
    return await _repository.getCachedTodos();
  }
}
