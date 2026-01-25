import 'package:control/control.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../data/todo_repository.dart';
import '../models/todo.dart';

part 'todo_controller.freezed.dart';

@freezed
sealed class TodoState with _$TodoState {
  const factory TodoState.initial() = Todo$InitialState;

  const factory TodoState.inProgress() = Todo$InProgressState;

  const factory TodoState.error(String message) = Todo$ErrorState;

  const factory TodoState.loaded(List<Todo> todos) = Todo$LoadedState;
}

final class TodoController extends StateController<TodoState>
    with SequentialControllerHandler {
  TodoController({
    required final ITodoRepository todoRepository,
    super.initialState = const TodoState.initial(),
  }) : _iTodoRepository = todoRepository;

  final ITodoRepository _iTodoRepository;

  void loadTodos() => handle(
    () async {
      setState(const TodoState.inProgress());

      final todos = await _iTodoRepository.getTodos();

      setState(TodoState.loaded(todos));
    },
    error: (error, stackTrace) async =>
        setState(TodoState.error(error.toString())),
  );

  void addTodo({required String title, required String description}) => handle(
    () async {
      if (state is Todo$LoadedState) {
        final currentState = state as Todo$LoadedState;
        final newTodo = Todo(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          description: description,
          createdAt: DateTime.now(),
        );

        await _iTodoRepository.saveTodo(newTodo);

        // Refresh the list
        final updatedTodos = [...currentState.todos, newTodo];
        setState(TodoState.loaded(updatedTodos));
      }
    },
    error: (error, stackTrace) async =>
        setState(TodoState.error(error.toString())),
  );

  void toggleTodo(String id) => handle(
    () async {
      if (state is Todo$LoadedState) {
        await _iTodoRepository.toggleTodoStatus(id);
        // Reload the list to reflect the change
        loadTodos();
      }
    },
    error: (error, stackTrace) async =>
        setState(TodoState.error(error.toString())),
  );

  void deleteTodo(String id) => handle(
    () async {
      if (state is Todo$LoadedState) {
        await _iTodoRepository.deleteTodo(id);
        // Reload the list to reflect the change
        loadTodos();
      }
    },
    error: (error, stackTrace) async =>
        setState(TodoState.error(error.toString())),
  );

  void updateTodo({
    required String id,
    required String title,
    required String description,
  }) => handle(
    () async {
      if (state is Todo$LoadedState) {
        final currentState = state as Todo$LoadedState;
        final todoIndex = currentState.todos.indexWhere(
          (todo) => todo.id == id,
        );

        if (todoIndex != -1) {
          final existingTodo = currentState.todos[todoIndex];
          final updatedTodo = existingTodo.copyWith(
            title: title,
            description: description,
          );

          await _iTodoRepository.updateTodo(updatedTodo);

          // Refresh the list
          final updatedTodos = List<Todo>.from(currentState.todos);
          updatedTodos[todoIndex] = updatedTodo;
          setState(TodoState.loaded(updatedTodos));
        }
      }
    },
    error: (error, stackTrace) async =>
        setState(TodoState.error(error.toString())),
  );
}
