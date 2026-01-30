import '../../repositories/todos_repository.dart';
import '../../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

class DeleteTodoUseCase {
  DeleteTodoUseCase(this._repository);

  final TodosRepository _repository;

  Future<Either<Failure, void>> call(int id) async {
    return await _repository.deleteTodo(id);
  }
}
