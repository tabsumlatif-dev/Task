import '../../../core/errors/exceptions.dart';
import '../../entities/todo.dart';
import '../../repositories/todos_repository.dart';
import '../../../core/errors/failures.dart';
import '../../../core/validators/validators.dart';
import 'package:dartz/dartz.dart';

class UpdateTodoUseCase {
  UpdateTodoUseCase(this._repository);

  final TodosRepository _repository;

  Future<Either<Failure, Todo>> call(Todo todo) async {
    try {
      // Validate input
      Validators.validateTodoTitle(todo.todo);

      return await _repository.updateTodo(todo);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message));
    }
  }
}
