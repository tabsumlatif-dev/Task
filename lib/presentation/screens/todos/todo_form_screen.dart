import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/validators/validators.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../bloc/auth/auth_cubit.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/todos/todos_cubit.dart';
import '../../bloc/todos/todos_state.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_indicator.dart';
import '../../../core/di/injection_container.dart';

class TodoFormScreen extends StatefulWidget {
  const TodoFormScreen({super.key, this.todoId});

  final int? todoId;

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  bool _completed = false;
  String? _titleError;
  bool _isLoading = false;
  DateTime? _dueDate;
  String _priority = 'Medium';

  @override
  void initState() {
    super.initState();
    if (widget.todoId != null) {
      _loadTodo();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _loadTodo() async {
    setState(() => _isLoading = true);
    final state = getIt<TodosCubit>().state;
    if (state is TodosLoaded) {
      final todo = state.todos.firstWhere(
        (t) => t.id == widget.todoId,
        orElse: () => throw Exception('Todo not found'),
      );
      _titleController.text = todo.todo;
      _completed = todo.completed;
    }
    setState(() => _isLoading = false);
  }

  Future<void> _handleSave() async {
    setState(() {
      _titleError = null;
    });

    try {
      Validators.validateTodoTitle(_titleController.text);
    } catch (e) {
      setState(() {
        _titleError = e.toString().replaceAll('Exception: ', '');
      });
      return;
    }

    if (_formKey.currentState!.validate()) {
      final todosCubit = getIt<TodosCubit>();
      final authCubit = getIt<AuthCubit>();
      final authState = authCubit.state;
      
      if (authState is AuthAuthenticated) {
        if (widget.todoId != null) {
          // Update existing todo
          final state = todosCubit.state;
          if (state is TodosLoaded) {
            final todo = state.todos.firstWhere((t) => t.id == widget.todoId);
            await todosCubit.updateTodo(
              todo.copyWith(
                todo: _titleController.text.trim(),
                completed: _completed,
              ),
            );
          }
        } else {
          // Add new todo - wait for it to complete
          await todosCubit.addTodo(
            todo: _titleController.text.trim(),
            completed: _completed,
            userId: authState.user.id,
          );
        }
        if (mounted) {
          context.pop();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.todoId != null ? 'Edit Task' : 'Add Task'),
        ),
        body: const Center(child: LoadingIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(widget.todoId != null ? 'Edit Task' : 'Add Task'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.todoId != null ? 'Edit Task' : 'Create New Task',
                          style: AppTextStyles.h3,
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          controller: _titleController,
                          label: 'Task Title',
                          hint: 'Describe the task briefly',
                          errorText: _titleError,
                          maxLines: 3,
                        ),
                        const SizedBox(height: 12),

                        // Completed toggle (pill)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => setState(() => _completed = !_completed),
                                icon: Icon(_completed ? Icons.check_circle : Icons.radio_button_unchecked),
                                label: Text(_completed ? 'Completed' : 'Mark as completed'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _handleSave,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                ),
                                child: const Text('Save Task'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: () {
                                if (mounted) context.pop();
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
