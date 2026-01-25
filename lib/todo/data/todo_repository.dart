import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

abstract interface class ITodoRepository {
  Future<List<Todo>> getTodos();
  Future<void> saveTodo(Todo todo);
  Future<void> updateTodo(Todo todo);
  Future<void> deleteTodo(String id);
  Future<void> toggleTodoStatus(String id);
}

final class TodoRepositoryImpl implements ITodoRepository {
  TodoRepositoryImpl({required this.sharedPreferences});

  final SharedPreferences sharedPreferences;
  static const String _key = 'todos';

  @override
  Future<List<Todo>> getTodos() async {
    final jsonString = sharedPreferences.getString(_key) ?? '[]';
    final List<dynamic> jsonList = json.decode(jsonString);

    return jsonList.map((json) => Todo.fromJson(json)).toList();
  }

  @override
  Future<void> saveTodo(Todo todo) async {
    final todos = await getTodos();
    todos.add(todo);
    await _saveTodos(todos);
  }

  @override
  Future<void> updateTodo(Todo todo) async {
    final todos = await getTodos();
    final index = todos.indexWhere((element) => element.id == todo.id);
    if (index != -1) {
      todos[index] = todo;
      await _saveTodos(todos);
    }
  }

  @override
  Future<void> deleteTodo(String id) async {
    final todos = await getTodos();
    todos.removeWhere((element) => element.id == id);
    await _saveTodos(todos);
  }

  @override
  Future<void> toggleTodoStatus(String id) async {
    final todos = await getTodos();
    final index = todos.indexWhere((element) => element.id == id);
    if (index != -1) {
      final todo = todos[index];
      todos[index] = todo.copyWith(isCompleted: !todo.isCompleted);
      await _saveTodos(todos);
    }
  }

  Future<void> _saveTodos(List<Todo> todos) async {
    final jsonString = json.encode(todos.map((todo) => todo.toJson()).toList());
    await sharedPreferences.setString(_key, jsonString);
  }
}
