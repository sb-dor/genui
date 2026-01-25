import 'package:flutter/material.dart';
import 'package:genui_project/todo/controller/todo_controller.dart';
import 'package:genui_project/todo/models/todo.dart';
import 'package:genui_project/todo/widgets/todo_config_widget.dart';

class TodoDesktopWidget extends StatefulWidget {
  const TodoDesktopWidget({super.key});

  @override
  State<TodoDesktopWidget> createState() => _TodoDesktopWidgetState();
}

class _TodoDesktopWidgetState extends State<TodoDesktopWidget> {
  late final _todoConfigInhWidget = TodoConfigInhWidget.of(context);

  late final _todoController = _todoConfigInhWidget.todoController;

  late final _todoDataController = _todoConfigInhWidget.todoDataController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todo App')),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 350,
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Colors.grey)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _addNewTodo(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Todo'),
                  ),
                ],
              ),
            ),
          ),
          // Main content
          Expanded(
            child: ListenableBuilder(
              listenable: _todoController,
              builder: (context, child) {
                return switch (_todoController.state) {
                  Todo$InitialState() => const Center(child: Text('No todos yet')),
                  Todo$InProgressState() => const Center(child: CircularProgressIndicator()),
                  Todo$ErrorState(:final message) => Center(child: Text('Error: $message')),
                  Todo$LoadedState(:final todos) => _buildTodoList(todos),
                };
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoList(List<Todo> todos) {
    if (todos.isEmpty) {
      return const Center(child: Text('No todos yet'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: todos.length,
      itemBuilder: (context, index) {
        final todo = todos[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: ListTile(
            leading: Checkbox(
              value: todo.isCompleted,
              onChanged: (value) {
                _todoController.toggleTodo(todo.id);
              },
            ),
            title: Text(
              todo.title,
              style: TextStyle(decoration: todo.isCompleted ? TextDecoration.lineThrough : null),
            ),
            subtitle: Text(
              todo.description,
              style: TextStyle(decoration: todo.isCompleted ? TextDecoration.lineThrough : null),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    _editTodo(context, todo);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    _todoController.deleteTodo(todo.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _addNewTodo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final titleController = TextEditingController();
        final descriptionController = TextEditingController();

        return AlertDialog(
          title: const Text('Add New Todo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  _todoController.addTodo(
                    title: titleController.text,
                    description: descriptionController.text,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _editTodo(BuildContext context, Todo todo) {
    showDialog(
      context: context,
      builder: (context) {
        final titleController = TextEditingController(text: todo.title);
        final descriptionController = TextEditingController(text: todo.description);

        return AlertDialog(
          title: const Text('Edit Todo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  _todoController.updateTodo(
                    id: todo.id,
                    title: titleController.text,
                    description: descriptionController.text,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }
}
