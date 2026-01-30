import 'package:equatable/equatable.dart';
import '../../../domain/entities/todo.dart';

abstract class TodosState extends Equatable {
  const TodosState();

  @override
  List<Object?> get props => [];
}

class TodosInitial extends TodosState {
  const TodosInitial();
}

class TodosLoading extends TodosState {
  const TodosLoading();
}

class TodosLoaded extends TodosState {
  const TodosLoaded({
    required this.todos,
    required this.hasMore,
    required this.isLoadingMore,
    this.error,
  });

  final List<Todo> todos;
  final bool hasMore;
  final bool isLoadingMore;
  final String? error;

  TodosLoaded copyWith({
    List<Todo>? todos,
    bool? hasMore,
    bool? isLoadingMore,
    String? error,
  }) {
    return TodosLoaded(
      todos: todos ?? this.todos,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
    );
  }

  @override
  List<Object?> get props => [todos, hasMore, isLoadingMore, error];
}

class TodosError extends TodosState {
  const TodosError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
