import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:tabassum_task/domain/usecases/auth/login_usecase.dart';
import 'package:tabassum_task/domain/repositories/auth_repository.dart';
import 'package:tabassum_task/domain/entities/user.dart';
import 'package:tabassum_task/core/errors/failures.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LoginUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = LoginUseCase(mockRepository);
  });

  const tUsername = 'testuser';
  const tPassword = 'password123';
  const tUser = User(id: 1, username: 'testuser');

  test('should return User when login succeeds', () async {
    // arrange
    when(() => mockRepository.login(
          username: tUsername,
          password: tPassword,
        )).thenAnswer((_) async => const Right(tUser));

    // act
    final result = await useCase(username: tUsername, password: tPassword);

    // assert
    expect(result, const Right(tUser));
    verify(() => mockRepository.login(
          username: tUsername,
          password: tPassword,
        )).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return ValidationFailure when username is invalid', () async {
    // act
    final result = await useCase(username: '', password: tPassword);

    // assert - use case returns Either<Failure, User>
    expect(result.isLeft(), true);
    result.fold(
      (l) => expect(l, isA<ValidationFailure>()),
      (_) => fail('Expected Left'),
    );
    verifyZeroInteractions(mockRepository);
  });

  test('should return ValidationFailure when password is invalid', () async {
    // act
    final result = await useCase(username: tUsername, password: '123');

    // assert - use case returns Either<Failure, User>
    expect(result.isLeft(), true);
    result.fold(
      (l) => expect(l, isA<ValidationFailure>()),
      (_) => fail('Expected Left'),
    );
    verifyZeroInteractions(mockRepository);
  });

  test('should return AuthFailure when login fails', () async {
    // arrange
    when(() => mockRepository.login(
          username: tUsername,
          password: tPassword,
        )).thenAnswer((_) async => const Left(AuthFailure(message: 'Invalid credentials')));

    // act
    final result = await useCase(username: tUsername, password: tPassword);

    // assert
    expect(result, const Left(AuthFailure(message: 'Invalid credentials')));
    verify(() => mockRepository.login(
          username: tUsername,
          password: tPassword,
        )).called(1);
  });
}
