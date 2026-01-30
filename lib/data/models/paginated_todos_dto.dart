import '../../domain/entities/todo.dart';
import '../../domain/entities/paginated_result.dart';
import 'todo_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'paginated_todos_dto.g.dart';

@JsonSerializable()
class PaginatedTodosDto {
  const PaginatedTodosDto({
    required this.todos,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<TodoDto> todos;
  final int total;
  final int skip;
  final int limit;

  factory PaginatedTodosDto.fromJson(Map<String, dynamic> json) =>
      _$PaginatedTodosDtoFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedTodosDtoToJson(this);

  PaginatedResult<Todo> toEntity() {
    return PaginatedResult<Todo>(
      items: todos.map((dto) => dto.toEntity()).toList(),
      total: total,
      skip: skip,
      limit: limit,
    );
  }
}
