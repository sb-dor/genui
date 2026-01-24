import 'package:flutter/material.dart';
import '../controller/todo_controller.dart';
import '../data/todo_repository.dart';
import '../widgets/controllers/todo_data_controller.dart';
import 'mobile/todo_mobile_widget.dart';
import 'tablet/todo_tablet_widget.dart';
import 'desktop/todo_desktop_widget.dart';

/// Inherited widgets that provides access to TodoConfigWidgetState throughout the widgets tree.
class TodoConfigInhWidget extends InheritedWidget {
  const TodoConfigInhWidget({super.key, required this.state, required super.child});

  static TodoConfigWidgetState of(BuildContext context) {
    final widget = context.getElementForInheritedWidgetOfExactType<TodoConfigInhWidget>()?.widget;
    assert(widget != null, 'TodoConfigInhWidget was not found in element tree');
    return (widget as TodoConfigInhWidget).state;
  }

  final TodoConfigWidgetState state;

  @override
  bool updateShouldNotify(TodoConfigInhWidget old) {
    return false;
  }
}

class TodoConfigWidget extends StatefulWidget {
  const TodoConfigWidget({super.key, required this.repository});

  final ITodoRepository repository;

  @override
  State<TodoConfigWidget> createState() => TodoConfigWidgetState();
}

class TodoConfigWidgetState extends State<TodoConfigWidget> {
  // Controller initialization and lifecycle management
  late final TodoController todoController;
  late final TodoDataController todoDataController;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    // Initialize the controllers with the repository
    todoController = TodoController(todoRepository: widget.repository);
    todoDataController = TodoDataController();

    _initControllers();
  }

  void _initControllers() {
    todoController.addListener(_onControllerUpdate);
    todoController.loadTodos();
  }

  void _onControllerUpdate() {
    setState(() {
      // Update UI when controller state changes
      if (todoController.state is Todo$LoadedState) {
        isLoading = false;
      }
    });
  }

  @override
  void dispose() {
    todoController.removeListener(_onControllerUpdate);
    todoController.dispose();
    todoDataController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : TodoConfigInhWidget(
            state: this,
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 600) {
                  // Mobile view
                  return TodoMobileWidget(
                    controller: todoController,
                    dataController: todoDataController,
                  );
                } else if (constraints.maxWidth < 1000) {
                  // Tablet view
                  return TodoTabletWidget(
                    controller: todoController,
                    dataController: todoDataController,
                  );
                } else {
                  // Desktop view
                  return TodoDesktopWidget(
                    controller: todoController,
                    dataController: todoDataController,
                  );
                }
              },
            ),
          );
  }
}
