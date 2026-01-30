import 'package:go_router/go_router.dart';
import '../screens/login/login_screen.dart';
import '../screens/todos/todos_list_screen.dart';
import '../screens/todos/todo_form_screen.dart';
import '../bloc/auth/auth_cubit.dart';
import '../bloc/auth/auth_state.dart';
import '../../core/di/injection_container.dart';

class AppRouter {
  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        final authCubit = getIt<AuthCubit>();
        final authState = authCubit.state;
        final isAuthenticated = authState is AuthAuthenticated;
        final isLoginRoute = state.matchedLocation == '/login';

        // If checking auth status, allow through (will be handled by cubit)
        if (authState is AuthInitial || authState is AuthLoading) {
          return null;
        }

        if (!isAuthenticated && !isLoginRoute) {
          return '/login';
        }
        if (isAuthenticated && isLoginRoute) {
          return '/todos';
        }
        return null;
      },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/todos',
        name: 'todos',
        builder: (context, state) => const TodosListScreen(),
        routes: [
          GoRoute(
            path: 'add',
            name: 'add-todo',
            builder: (context, state) => const TodoFormScreen(),
          ),
          GoRoute(
            path: 'edit/:id',
            name: 'edit-todo',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return TodoFormScreen(todoId: id);
            },
          ),
        ],
      ),
    ],
    );
  }

  static final GoRouter router = createRouter();
}
