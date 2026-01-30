import '../entities/todo.dart';
import '../entities/paginated_result.dart';
import '../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

abstract class TodosRepository {
  /// Get paginated todos
  Future<Either<Failure, PaginatedResult<Todo>>> getTodos({
    required int limit,
    required int skip,
  });

  /// Get a single todo by id
  Future<Either<Failure, Todo>> getTodoById(int id);

  /// Add a new todo
  Future<Either<Failure, Todo>> addTodo({
    required String todo,
    required bool completed,
    required int userId,
  });

  /// Update an existing todo
  Future<Either<Failure, Todo>> updateTodo(Todo todo);

  /// Delete a todo
  Future<Either<Failure, void>> deleteTodo(int id);

  /// Get cached todos
  Future<Either<Failure, List<Todo>>> getCachedTodos();

  /// Sync todos with remote
  Future<Either<Failure, PaginatedResult<Todo>>> syncTodos({
    required int limit,
    required int skip,
  });
}
