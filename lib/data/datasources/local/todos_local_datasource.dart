import 'package:drift/drift.dart';
import '../../../core/errors/exceptions.dart';
import '../../../domain/entities/todo.dart' as domain;
import '../../database/app_database.dart';

abstract class TodosLocalDataSource {
  Future<List<domain.Todo>> getCachedTodos();
  Future<void> cacheTodos(List<domain.Todo> todos);
  Future<void> cacheTodo(domain.Todo todo);
  Future<void> updateCachedTodo(domain.Todo todo);
  Future<void> deleteCachedTodo(int id);
  Future<void> clearCache();
}

class TodosLocalDataSourceImpl implements TodosLocalDataSource {
  TodosLocalDataSourceImpl(this._database);

  final AppDatabase _database;

  @override
  Future<List<domain.Todo>> getCachedTodos() async {
    try {
      final todos = await _database.select(_database.todos).get();
      return todos.map((todo) => todo.toDomainEntity()).toList();
    } catch (e) {
      throw CacheException(message: 'Failed to get cached todos: $e');
    }
  }

  @override
  Future<void> cacheTodos(List<domain.Todo> todos) async {
    try {
      await _database.batch((batch) {
        for (final todo in todos) {
          batch.insert(
            _database.todos,
            TodosCompanion(
              id: Value(todo.id),
              todo: Value(todo.todo),
              completed: Value(todo.completed),
              userId: Value(todo.userId),
            ),
            mode: InsertMode.replace,
          );
        }
      });
    } catch (e) {
      throw CacheException(message: 'Failed to cache todos: $e');
    }
  }

  @override
  Future<void> cacheTodo(domain.Todo todo) async {
    try {
      await _database.into(_database.todos).insert(
            TodosCompanion(
              id: Value(todo.id),
              todo: Value(todo.todo),
              completed: Value(todo.completed),
              userId: Value(todo.userId),
            ),
            mode: InsertMode.replace,
          );
    } catch (e) {
      throw CacheException(message: 'Failed to cache todo: $e');
    }
  }

  @override
  Future<void> updateCachedTodo(domain.Todo todo) async {
    try {
      await (_database.update(_database.todos)
            ..where((t) => t.id.equals(todo.id)))
          .write(
            TodosCompanion(
              todo: Value(todo.todo),
              completed: Value(todo.completed),
              userId: Value(todo.userId),
            ),
          );
    } catch (e) {
      throw CacheException(message: 'Failed to update cached todo: $e');
    }
  }

  @override
  Future<void> deleteCachedTodo(int id) async {
    try {
      await (_database.delete(_database.todos)..where((t) => t.id.equals(id)))
          .go();
    } catch (e) {
      throw CacheException(message: 'Failed to delete cached todo: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await _database.delete(_database.todos).go();
    } catch (e) {
      throw CacheException(message: 'Failed to clear cache: $e');
    }
  }
}
