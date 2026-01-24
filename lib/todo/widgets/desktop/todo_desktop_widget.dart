import 'package:flutter/material.dart';
import 'package:genui_project/todo/controller/todo_controller.dart';
import 'package:genui_project/todo/models/todo.dart';
import 'package:genui_project/todo/widgets/controllers/todo_data_controller.dart';

class TodoDesktopWidget extends StatelessWidget {
  const TodoDesktopWidget({Key? key, required this.controller, required this.dataController})
    : super(key: key);

  final TodoController controller;
  final TodoDataController dataController;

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
              listenable: controller,
              builder: (context, child) {
                return switch (controller.state) {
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
                controller.toggleTodo(todo.id);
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
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                controller.deleteTodo(todo.id);
              },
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
                  controller.addTodo(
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
}
