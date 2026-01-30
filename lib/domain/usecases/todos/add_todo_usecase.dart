import '../../../core/errors/exceptions.dart';
import '../../entities/todo.dart';
import '../../repositories/todos_repository.dart';
import '../../../core/errors/failures.dart';
import '../../../core/validators/validators.dart';
import 'package:dartz/dartz.dart';

class AddTodoUseCase {
  AddTodoUseCase(this._repository);

  final TodosRepository _repository;

  Future<Either<Failure, Todo>> call({
    required String todo,
    required bool completed,
    required int userId,
  }) async {
    try {
      // Validate input
      Validators.validateTodoTitle(todo);

      return await _repository.addTodo(
        todo: todo,
        completed: completed,
        userId: userId,
      );
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message));
    }
  }
}
