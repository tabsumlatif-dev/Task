import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../bloc/todos/todos_cubit.dart';
import '../../bloc/todos/todos_state.dart';
import '../../bloc/auth/auth_cubit.dart';
import '../../widgets/todo_item.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/error_banner.dart';
import '../../../core/di/injection_container.dart';
import '../../../domain/entities/todo.dart';

class TodosListScreen extends StatefulWidget {
  const TodosListScreen({super.key});

  @override
  State<TodosListScreen> createState() => _TodosListScreenState();
}

class _TodosListScreenState extends State<TodosListScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    getIt<TodosCubit>().loadTodos();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Todo> _filterTodos(List<Todo> todos) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return todos;
    return todos.where((t) => t.todo.toLowerCase().contains(q)).toList();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      getIt<TodosCubit>().loadMore();
    }
  }

  Future<void> _handleRefresh() async {
    await getIt<TodosCubit>().refresh();
  }

  void _handleLogout() {
    getIt<AuthCubit>().logout();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<TodosCubit>()),
        BlocProvider.value(value: getIt<AuthCubit>()),
      ],
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tasks', style: AppTextStyles.h3.copyWith(color: Theme.of(context).colorScheme.onBackground)),
              const SizedBox(height: 2),
              Text('Manage your tasks efficiently', textAlign: TextAlign.center, style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _handleLogout,
              tooltip: 'Logout',
            ),
          ],
        ),
        body: BlocBuilder<TodosCubit, TodosState>(
          builder: (context, state) {
            if (state is TodosInitial || state is TodosLoading) {
              return const Center(child: LoadingIndicator());
            }

            if (state is TodosError) {
              debugPrint(' Todos Error: ${state.message}');
              return Center(child: ErrorBanner(message: state.message, onRetry: () => getIt<TodosCubit>().loadTodos()));
            }

            if (state is TodosLoaded) {
              return RefreshIndicator(
                onRefresh: _handleRefresh,
                child: Column(
                  children: [
                    // Top search & stats bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Search tasks',
                                prefixIcon: const Icon(Icons.search),
                                isDense: true,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onChanged: (q) => setState(() => _searchQuery = q),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _searchQuery.trim().isEmpty
                                    ? '${state.todos.length} items'
                                    : '${_filterTodos(state.todos).length} of ${state.todos.length}',
                                style: AppTextStyles.bodySmall,
                              ),
                              Text(state.hasMore ? 'More available' : 'All loaded', style: AppTextStyles.bodySmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (state.error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ErrorBanner(message: state.error!, onRetry: () => getIt<TodosCubit>().loadTodos()),
                      ),

                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final filtered = _filterTodos(state.todos);
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            child: filtered.isEmpty
                                ? SingleChildScrollView(
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    key: ValueKey<String>('empty-$_searchQuery'),
                                    child: SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.6,
                                      child: Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.search_off, size: 72, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                            const SizedBox(height: 12),
                                            Text(
                                              _searchQuery.trim().isEmpty ? 'No tasks yet' : 'No tasks match your search',
                                              style: AppTextStyles.h3.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              _searchQuery.trim().isEmpty
                                                  ? 'Tap the + button to add your first task'
                                                  : 'Try a different search term',
                                              style: AppTextStyles.bodyMedium.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    key: ValueKey<int>(filtered.length),
                                    controller: _scrollController,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    itemCount: filtered.length + (state.isLoadingMore && _searchQuery.trim().isEmpty ? 1 : 0),
                                    itemBuilder: (context, index) {
                                      if (index == filtered.length) {
                                        return const Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: Center(child: LoadingIndicator()),
                                        );
                                      }

                                      final todo = filtered[index];
                                      return TodoItem(
                                        todo: todo,
                                        onTap: () => context.push('/todos/edit/${todo.id}'),
                                        onToggle: (completed) => getIt<TodosCubit>().updateTodo(todo.copyWith(completed: completed)),
                                        onDelete: () => getIt<TodosCubit>().deleteTodo(todo.id),
                                      );
                                    },
                                  ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/todos/add'),
          icon: const Icon(Icons.add),
          label: const Text('Add Task'),
        ),
      ),
    );
  }
}
