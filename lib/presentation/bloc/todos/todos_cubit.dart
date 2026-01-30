import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/todo.dart';
import '../../../domain/usecases/todos/get_todos_usecase.dart';
import '../../../domain/usecases/todos/add_todo_usecase.dart';
import '../../../domain/usecases/todos/update_todo_usecase.dart';
import '../../../domain/usecases/todos/delete_todo_usecase.dart';
import '../../../domain/usecases/todos/get_cached_todos_usecase.dart';
import '../../../core/errors/failures.dart';
import '../../../core/constants/app_constants.dart';
import 'todos_state.dart';

class TodosCubit extends Cubit<TodosState> {
  TodosCubit(
    this._getTodosUseCase,
    this._addTodoUseCase,
    this._updateTodoUseCase,
    this._deleteTodoUseCase,
    this._getCachedTodosUseCase,
  ) : super(const TodosInitial());

  final GetTodosUseCase _getTodosUseCase;
  final AddTodoUseCase _addTodoUseCase;
  final UpdateTodoUseCase _updateTodoUseCase;
  final DeleteTodoUseCase _deleteTodoUseCase;
  final GetCachedTodosUseCase _getCachedTodosUseCase;

  int _currentSkip = 0;
  final int _limit = AppConstants.defaultPageSize;
  List<Todo> _allTodos = [];

  Future<void> loadTodos({bool refresh = false}) async {
    if (refresh) {
      _currentSkip = 0;
      _allTodos = [];
      emit(const TodosLoading());
    } else {
      emit(
        TodosLoaded(
          todos: _allTodos,
          hasMore: true,
          isLoadingMore: true,
        ),
      );
    }

    // Load cached todos first if initial load
    if (_allTodos.isEmpty) {
      final cachedResult = await _getCachedTodosUseCase();
      cachedResult.fold(
        (_) {},
        (cachedTodos) {
          if (cachedTodos.isNotEmpty) {
            _allTodos = cachedTodos;
            emit(
              TodosLoaded(
                todos: _allTodos,
                hasMore: true,
                isLoadingMore: false,
              ),
            );
          }
        },
      );
    }

    // Fetch from network
    final result = await _getTodosUseCase(
      limit: _limit,
      skip: _currentSkip,
    );

    result.fold(
      (failure) {
        if (_allTodos.isEmpty) {
          emit(TodosError(_mapFailureToMessage(failure)));
        } else {
          // Show cached data with error
          emit(
            TodosLoaded(
              todos: _allTodos,
              hasMore: false,
              isLoadingMore: false,
              error: _mapFailureToMessage(failure),
            ),
          );
        }
      },
      (paginatedResult) {
        if (refresh) {
          _allTodos = paginatedResult.items;
        } else {
          // Append new items, avoiding duplicates
          final existingIds = _allTodos.map((t) => t.id).toSet();
          final newTodos = paginatedResult.items
              .where((todo) => !existingIds.contains(todo.id))
              .toList();
          _allTodos.addAll(newTodos);
        }

        _currentSkip = _allTodos.length;

        emit(
          TodosLoaded(
            todos: _allTodos,
            hasMore: paginatedResult.hasMore,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  Future<void> loadMore() async {
    final currentState = state;
    if (currentState is TodosLoaded && currentState.hasMore && !currentState.isLoadingMore) {
      await loadTodos(refresh: false);
    }
  }

  Future<void> refresh() async {
    await loadTodos(refresh: true);
  }

  Future<void> addTodo({
    required String todo,
    required bool completed,
    required int userId,
  }) async {
    final result = await _addTodoUseCase(
      todo: todo,
      completed: completed,
      userId: userId,
    );

    result.fold(
      (failure) {
        final currentState = state;
        if (currentState is TodosLoaded) {
          emit(
            currentState.copyWith(
              error: _mapFailureToMessage(failure),
            ),
          );
        } else {
          // If state is not loaded, emit error state
          emit(TodosError(_mapFailureToMessage(failure)));
        }
      },
      (newTodo) {
        final currentState = state;
        // Always ensure we have a loaded state to add the todo
        if (currentState is TodosLoaded) {
          // Add to existing list at the beginning
          _allTodos.insert(0, newTodo);
          // Create a new list instance to ensure UI rebuilds
          final updatedTodos = List<Todo>.from(_allTodos);
          emit(
            TodosLoaded(
              todos: updatedTodos,
              hasMore: currentState.hasMore,
              isLoadingMore: false,
            ),
          );
        } else {
          // If state is not loaded, initialize with the new todo
          _allTodos = [newTodo];
          emit(
            TodosLoaded(
              todos: List<Todo>.from(_allTodos),
              hasMore: false,
              isLoadingMore: false,
            ),
          );
        }
        // Log for debugging
        debugPrint('✅ Todo added successfully: ${newTodo.todo} (ID: ${newTodo.id})');
        debugPrint('📋 Current todos count: ${_allTodos.length}');
      },
    );
  }

  Future<void> updateTodo(Todo todo) async {
    // Optimistic update
    final currentState = state;
    if (currentState is TodosLoaded) {
      final index = _allTodos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        _allTodos[index] = todo;
        emit(
          currentState.copyWith(
            todos: _allTodos,
          ),
        );
      }
    }

    final result = await _updateTodoUseCase(todo);

    result.fold(
      (failure) {
        // Revert optimistic update on error
        loadTodos(refresh: true);
      },
      (updatedTodo) {
        final currentState = state;
        if (currentState is TodosLoaded) {
          final index = _allTodos.indexWhere((t) => t.id == updatedTodo.id);
          if (index != -1) {
            _allTodos[index] = updatedTodo;
            emit(
              currentState.copyWith(
                todos: _allTodos,
              ),
            );
          }
        }
      },
    );
  }

  Future<void> deleteTodo(int id) async {
    // Optimistic delete
    final currentState = state;
    Todo? deletedTodo;
    if (currentState is TodosLoaded) {
      final index = _allTodos.indexWhere((t) => t.id == id);
      if (index != -1) {
        deletedTodo = _allTodos[index];
        _allTodos.removeAt(index);
        emit(
          currentState.copyWith(
            todos: _allTodos,
          ),
        );
      }
    }

    final result = await _deleteTodoUseCase(id);

    result.fold(
      (failure) {
        // Revert optimistic delete on error
        if (deletedTodo != null) {
          _allTodos.insert(0, deletedTodo);
          final currentState = state;
          if (currentState is TodosLoaded) {
            emit(
              currentState.copyWith(
                todos: _allTodos,
                error: _mapFailureToMessage(failure),
              ),
            );
          }
        }
      },
      (_) {
        // Success - already removed optimistically
      },
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case NetworkFailure _:
        return failure.message ?? 'Network error occurred';
      case ValidationFailure _:
        return failure.message ?? 'Validation failed';
      case ServerFailure _:
        return failure.message ?? 'Server error occurred';
      default:
        return failure.message ?? 'An unknown error occurred';
    }
  }
}
