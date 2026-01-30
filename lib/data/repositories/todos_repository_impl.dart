import 'package:flutter/foundation.dart';
import '../../domain/entities/todo.dart';
import '../../domain/entities/paginated_result.dart';
import '../../domain/repositories/todos_repository.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/exceptions.dart';
import '../datasources/remote/todos_remote_datasource.dart';
import '../datasources/local/todos_local_datasource.dart';
import '../models/todo_dto.dart';
import 'package:dartz/dartz.dart';

class TodosRepositoryImpl implements TodosRepository {
  TodosRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  final TodosRemoteDataSource _remoteDataSource;
  final TodosLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, PaginatedResult<Todo>>> getTodos({
    required int limit,
    required int skip,
  }) async {
    try {
      final result = await _remoteDataSource.getTodos(
        limit: limit,
        skip: skip,
      );

      // Cache the todos
      final todosToCache = result.todos.map((dto) => dto.toEntity()).toList();
      await _localDataSource.cacheTodos(todosToCache);

      return Right(result.toEntity());
    } on NetworkException catch (e) {
      // On network error, try to return cached data
      final cachedTodos = await _localDataSource.getCachedTodos();
      if (cachedTodos.isNotEmpty) {
        // Return cached data with pagination info
        final paginated = PaginatedResult<Todo>(
          items: cachedTodos.skip(skip).take(limit).toList(),
          total: cachedTodos.length,
          skip: skip,
          limit: limit,
        );
        return Right(paginated);
      }
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> getTodoById(int id) async {
    try {
      final dto = await _remoteDataSource.getTodoById(id);
      final todo = dto.toEntity();
      
      // Cache the todo
      await _localDataSource.cacheTodo(todo);
      
      return Right(todo);
    } on NetworkException {
      // Try cache
      final cachedTodos = await _localDataSource.getCachedTodos();
      final cached = cachedTodos.firstWhere(
        (todo) => todo.id == id,
        orElse: () => throw CacheException(message: 'Todo not found in cache'),
      );
      return Right(cached);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> addTodo({
    required String todo,
    required bool completed,
    required int userId,
  }) async {
    try {
      final dto = await _remoteDataSource.addTodo(
        todo: todo,
        completed: completed,
        userId: userId,
      );
      final entity = dto.toEntity();

      // Cache the new todo
      await _localDataSource.cacheTodo(entity);

      return Right(entity);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> updateTodo(Todo todo) async {
    try {
      final dto = TodoDto(
        id: todo.id,
        todo: todo.todo,
        completed: todo.completed,
        userId: todo.userId,
      );
      final updatedDto = await _remoteDataSource.updateTodo(dto);
      final updated = updatedDto.toEntity();

      // Update cache
      await _localDataSource.updateCachedTodo(updated);

      return Right(updated);
    } on ServerException catch (e) {
      // Handle 404 for locally-added todos (DummyJSON doesn't persist them)
      // If it's a 404, treat it as a local-only todo and update cache
      final message = e.message?.toLowerCase() ?? '';
      if (message.contains('404') || message.contains('not found')) {
        // This is likely a locally-added todo, update cache only
        debugPrint('ℹ️ Locally-added todo (ID: ${todo.id}) - updating cache only');
        await _localDataSource.updateCachedTodo(todo);
        return Right(todo); // Return the updated todo from input
      }
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      // Optimistically update cache on network error
      await _localDataSource.updateCachedTodo(todo);
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTodo(int id) async {
    try {
      await _remoteDataSource.deleteTodo(id);

      // Remove from cache
      await _localDataSource.deleteCachedTodo(id);

      return const Right(null);
    } on ServerException catch (e) {
      // Handle 404 for locally-added todos (DummyJSON doesn't persist them)
      // If it's a 404, treat it as a local-only todo and delete from cache
      final message = e.message?.toLowerCase() ?? '';
      if (message.contains('404') || message.contains('not found')) {
        // This is likely a locally-added todo, delete from cache only
        debugPrint('ℹ️ Locally-added todo (ID: $id) - deleting from cache only');
        await _localDataSource.deleteCachedTodo(id);
        return const Right(null); // Success for local-only todos
      }
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      // Optimistically remove from cache on network error
      await _localDataSource.deleteCachedTodo(id);
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Todo>>> getCachedTodos() async {
    try {
      final todos = await _localDataSource.getCachedTodos();
      return Right(todos);
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaginatedResult<Todo>>> syncTodos({
    required int limit,
    required int skip,
  }) async {
    return getTodos(limit: limit, skip: skip);
  }
}
