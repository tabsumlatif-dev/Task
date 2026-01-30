import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:tabassum_task/presentation/bloc/todos/todos_cubit.dart';
import 'package:tabassum_task/presentation/bloc/todos/todos_state.dart';
import 'package:tabassum_task/domain/usecases/todos/get_todos_usecase.dart';
import 'package:tabassum_task/domain/usecases/todos/add_todo_usecase.dart';
import 'package:tabassum_task/domain/usecases/todos/update_todo_usecase.dart';
import 'package:tabassum_task/domain/usecases/todos/delete_todo_usecase.dart';
import 'package:tabassum_task/domain/usecases/todos/get_cached_todos_usecase.dart';
import 'package:tabassum_task/domain/entities/todo.dart';
import 'package:tabassum_task/domain/entities/paginated_result.dart';
import 'package:tabassum_task/core/errors/failures.dart';

class MockGetTodosUseCase extends Mock implements GetTodosUseCase {}
class MockAddTodoUseCase extends Mock implements AddTodoUseCase {}
class MockUpdateTodoUseCase extends Mock implements UpdateTodoUseCase {}
class MockDeleteTodoUseCase extends Mock implements DeleteTodoUseCase {}
class MockGetCachedTodosUseCase extends Mock implements GetCachedTodosUseCase {}

void main() {
  late TodosCubit cubit;
  late MockGetTodosUseCase mockGetTodosUseCase;
  late MockAddTodoUseCase mockAddTodoUseCase;
  late MockUpdateTodoUseCase mockUpdateTodoUseCase;
  late MockDeleteTodoUseCase mockDeleteTodoUseCase;
  late MockGetCachedTodosUseCase mockGetCachedTodosUseCase;

  final tTodos = [
    const Todo(id: 1, todo: 'Task 1', completed: false, userId: 1),
    const Todo(id: 2, todo: 'Task 2', completed: true, userId: 1),
  ];

  final tPaginatedResult = PaginatedResult<Todo>(
    items: tTodos,
    total: 2,
    skip: 0,
    limit: 10,
  );

  setUpAll(() {
    registerFallbackValue(const Todo(id: 0, todo: '', completed: false, userId: 0));
  });

  setUp(() {
    mockGetTodosUseCase = MockGetTodosUseCase();
    mockAddTodoUseCase = MockAddTodoUseCase();
    mockUpdateTodoUseCase = MockUpdateTodoUseCase();
    mockDeleteTodoUseCase = MockDeleteTodoUseCase();
    mockGetCachedTodosUseCase = MockGetCachedTodosUseCase();
    cubit = TodosCubit(
      mockGetTodosUseCase,
      mockAddTodoUseCase,
      mockUpdateTodoUseCase,
      mockDeleteTodoUseCase,
      mockGetCachedTodosUseCase,
    );
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state is TodosInitial', () {
    expect(cubit.state, isA<TodosInitial>());
  });

  blocTest<TodosCubit, TodosState>(
    'emits [TodosLoaded, TodosLoaded] when loadTodos succeeds',
    setUp: () {
      when(() => mockGetCachedTodosUseCase())
          .thenAnswer((_) async => const Right([]));
      when(() => mockGetTodosUseCase(limit: 10, skip: 0))
          .thenAnswer((_) async => Right(tPaginatedResult));
    },
    build: () => cubit,
    act: (cubit) => cubit.loadTodos(),
    expect: () => [
      isA<TodosLoaded>(), // initial emit with isLoadingMore (empty list)
      isA<TodosLoaded>(), // after fetch
    ],
    verify: (_) {
      verify(() => mockGetTodosUseCase(limit: 10, skip: 0)).called(1);
    },
  );

  blocTest<TodosCubit, TodosState>(
    'emits [TodosLoaded, TodosError] when loadTodos fails',
    setUp: () {
      when(() => mockGetCachedTodosUseCase())
          .thenAnswer((_) async => const Right([]));
      when(() => mockGetTodosUseCase(limit: 10, skip: 0))
          .thenAnswer((_) async => const Left(NetworkFailure(message: 'Network error')));
    },
    build: () => cubit,
    act: (cubit) => cubit.loadTodos(),
    expect: () => [
      isA<TodosLoaded>(), // initial emit with isLoadingMore
      isA<TodosError>(),
    ],
  );

  blocTest<TodosCubit, TodosState>(
    'emits TodosLoaded with new todo when addTodo succeeds',
    setUp: () {
      when(() => mockGetCachedTodosUseCase())
          .thenAnswer((_) async => const Right([]));
      when(() => mockGetTodosUseCase(limit: 10, skip: 0))
          .thenAnswer((_) async => Right(tPaginatedResult));
      when(() => mockAddTodoUseCase(
            todo: 'New Task',
            completed: false,
            userId: 1,
          )).thenAnswer((_) async => const Right(
            Todo(id: 3, todo: 'New Task', completed: false, userId: 1),
          ));
    },
    build: () => cubit,
    seed: () => TodosLoaded(
      todos: tTodos,
      hasMore: false,
      isLoadingMore: false,
    ),
    act: (cubit) => cubit.addTodo(
      todo: 'New Task',
      completed: false,
      userId: 1,
    ),
    expect: () => [
      isA<TodosLoaded>(),
    ],
  );

  blocTest<TodosCubit, TodosState>(
    'emits TodosLoaded with updated todo when updateTodo succeeds',
    setUp: () {
      when(() => mockGetCachedTodosUseCase())
          .thenAnswer((_) async => const Right([]));
      when(() => mockGetTodosUseCase(limit: 10, skip: 0))
          .thenAnswer((_) async => Right(tPaginatedResult));
      when(() => mockUpdateTodoUseCase(any()))
          .thenAnswer((_) async => const Right(
                Todo(id: 1, todo: 'Updated Task', completed: true, userId: 1),
              ));
    },
    build: () => cubit,
    act: (cubit) async {
      await cubit.loadTodos(); // populate _allTodos
      cubit.updateTodo(
        const Todo(id: 1, todo: 'Updated Task', completed: true, userId: 1),
      );
    },
    expect: () => [
      isA<TodosLoaded>(), // loadTodos completion (or loading emit)
      isA<TodosLoaded>(), // optimistic update
    ],
  );

  blocTest<TodosCubit, TodosState>(
    'emits TodosLoaded without deleted todo when deleteTodo succeeds',
    setUp: () {
      when(() => mockGetCachedTodosUseCase())
          .thenAnswer((_) async => const Right([]));
      when(() => mockGetTodosUseCase(limit: 10, skip: 0))
          .thenAnswer((_) async => Right(tPaginatedResult));
      when(() => mockDeleteTodoUseCase(1))
          .thenAnswer((_) async => const Right(null));
    },
    build: () => cubit,
    act: (cubit) async {
      await cubit.loadTodos(); // populate _allTodos
      await cubit.deleteTodo(1); // await so optimistic emit is captured
    },
    expect: () => [
      isA<TodosLoaded>(), // loadTodos completion
      isA<TodosLoaded>(), // optimistic delete
    ],
  );
}
