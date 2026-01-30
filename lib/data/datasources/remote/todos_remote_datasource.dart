
import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/network/dio_client.dart';
import '../../models/paginated_todos_dto.dart';
import '../../models/todo_dto.dart';

abstract class TodosRemoteDataSource {
  Future<PaginatedTodosDto> getTodos({
    required int limit,
    required int skip,
  });

  Future<TodoDto> getTodoById(int id);

  Future<TodoDto> addTodo({
    required String todo,
    required bool completed,
    required int userId,
  });

  Future<TodoDto> updateTodo(TodoDto todo);

  Future<void> deleteTodo(int id);
}

class TodosRemoteDataSourceImpl implements TodosRemoteDataSource {
  TodosRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<PaginatedTodosDto> getTodos({
    required int limit,
    required int skip,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        ApiConstants.todosEndpoint,
        queryParameters: {
          'limit': limit,
          'skip': skip,
        },
      );

      if (response.statusCode == 200) {
        return PaginatedTodosDto.fromJson(
          response.data as Map<String, dynamic>,
        );
      } else {
        throw ServerException(
          message: 'Failed to fetch todos: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<TodoDto> getTodoById(int id) async {
    try {
      final response = await _dioClient.dio.get(
        '${ApiConstants.todosEndpoint}/$id',
      );

      if (response.statusCode == 200) {
        return TodoDto.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: 'Failed to fetch todo: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<TodoDto> addTodo({
    required String todo,
    required bool completed,
    required int userId,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        '${ApiConstants.todosEndpoint}/add',
        data: {
          'todo': todo,
          'completed': completed,
          'userId': userId,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return TodoDto.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(
          message: 'Failed to add todo: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<TodoDto> updateTodo(TodoDto todo) async {
    try {
      final response = await _dioClient.dio.put(
        '${ApiConstants.todosEndpoint}/${todo.id}',
        data: todo.toJson(),
      );

      if (response.statusCode == 200) {
        return TodoDto.fromJson(response.data as Map<String, dynamic>);
      } else {
        // Check if it's a 404 (locally-added todo)
        if (response.statusCode == 404) {
          throw ServerException(
            message: 'Resource not found (404). This may be a locally-added item.',
          );
        }
        throw ServerException(
          message: 'Failed to update todo: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      // Check if it's a 404 error
      if (e.response?.statusCode == 404) {
        throw ServerException(
          message: 'Resource not found (404). This may be a locally-added item.',
        );
      }
      throw _dioClient.handleError(e);
    } catch (e) {
      if (e is ServerException) {
        rethrow;
      }
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteTodo(int id) async {
    try {
      final response = await _dioClient.dio.delete(
        '${ApiConstants.todosEndpoint}/$id',
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        // Check if it's a 404 (locally-added todo)
        if (response.statusCode == 404) {
          throw ServerException(
            message: 'Resource not found (404). This may be a locally-added item.',
          );
        }
        throw ServerException(
          message: 'Failed to delete todo: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      // Check if it's a 404 error
      if (e.response?.statusCode == 404) {
        throw ServerException(
          message: 'Resource not found (404). This may be a locally-added item.',
        );
      }
      throw _dioClient.handleError(e);
    } catch (e) {
      if (e is ServerException) {
        rethrow;
      }
      throw ServerException(message: e.toString());
    }
  }
}
