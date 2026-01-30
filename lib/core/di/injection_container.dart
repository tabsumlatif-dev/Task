import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/dio_client.dart';
import '../../data/datasources/remote/auth_remote_datasource.dart';
import '../../data/datasources/remote/todos_remote_datasource.dart';
import '../../data/datasources/local/secure_storage_datasource.dart';
import '../../data/datasources/local/todos_local_datasource.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/todos_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/todos_repository.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/auth/is_authenticated_usecase.dart';
import '../../domain/usecases/todos/get_todos_usecase.dart';
import '../../domain/usecases/todos/add_todo_usecase.dart';
import '../../domain/usecases/todos/update_todo_usecase.dart';
import '../../domain/usecases/todos/delete_todo_usecase.dart';
import '../../domain/usecases/todos/get_cached_todos_usecase.dart';
import '../../presentation/bloc/auth/auth_cubit.dart';
import '../../presentation/bloc/todos/todos_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // External dependencies
  getIt.registerLazySingleton<DioClient>(() => DioClient());
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // Data sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<TodosRemoteDataSource>(
    () => TodosRemoteDataSourceImpl(getIt<DioClient>()),
  );
  getIt.registerLazySingleton<SecureStorageDataSource>(
    () => SecureStorageDataSourceImpl(getIt<FlutterSecureStorage>()),
  );
  getIt.registerLazySingleton<TodosLocalDataSource>(
    () => TodosLocalDataSourceImpl(getIt<AppDatabase>()),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<AuthRemoteDataSource>(),
      getIt<SecureStorageDataSource>(),
    ),
  );
  getIt.registerLazySingleton<TodosRepository>(
    () => TodosRepositoryImpl(
      getIt<TodosRemoteDataSource>(),
      getIt<TodosLocalDataSource>(),
    ),
  );

  // Use cases - Auth
  getIt.registerLazySingleton(() => LoginUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(
    () => GetCurrentUserUseCase(getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton(
    () => IsAuthenticatedUseCase(getIt<AuthRepository>()),
  );

  // Use cases - Todos
  getIt.registerLazySingleton(() => GetTodosUseCase(getIt<TodosRepository>()));
  getIt.registerLazySingleton(() => AddTodoUseCase(getIt<TodosRepository>()));
  getIt.registerLazySingleton(
    () => UpdateTodoUseCase(getIt<TodosRepository>()),
  );
  getIt.registerLazySingleton(
    () => DeleteTodoUseCase(getIt<TodosRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetCachedTodosUseCase(getIt<TodosRepository>()),
  );

  // Bloc/Cubit - Use lazySingleton to maintain state
  getIt.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      getIt<LoginUseCase>(),
      getIt<LogoutUseCase>(),
      getIt<GetCurrentUserUseCase>(),
      getIt<IsAuthenticatedUseCase>(),
    ),
  );
  getIt.registerLazySingleton<TodosCubit>(
    () => TodosCubit(
      getIt<GetTodosUseCase>(),
      getIt<AddTodoUseCase>(),
      getIt<UpdateTodoUseCase>(),
      getIt<DeleteTodoUseCase>(),
      getIt<GetCachedTodosUseCase>(),
    ),
  );
}
