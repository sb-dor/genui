import 'package:flutter/foundation.dart';
import 'package:genui_project/todo/models/todo.dart';

class TodoDataController with ChangeNotifier {
  final List<Todo> _selectedTodos = [];
  List<Todo> get selectedTodos => _selectedTodos;

  String? _searchQuery;
  String? get searchQuery => _searchQuery;

  void addTodoToSelection(Todo todo) {
    _selectedTodos.add(todo);
    notifyListeners();
  }

  void removeTodoFromSelection(Todo todo) {
    _selectedTodos.remove(todo);
    notifyListeners();
  }

  void clearSelection() {
    _selectedTodos.clear();
    notifyListeners();
  }

  void setSearchQuery(String? query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleTodoSelection(Todo todo) {
    if (_selectedTodos.contains(todo)) {
      _selectedTodos.remove(todo);
    } else {
      _selectedTodos.add(todo);
    }
    notifyListeners();
  }
}
