import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'snake_game.dart';
import 'todo/widgets/todo_config_widget.dart';
import 'todo/data/todo_repository.dart';

late final SharedPreferences sharedPreferences;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  sharedPreferences = await SharedPreferences.getInstance();
  final todoRepository = TodoRepositoryImpl(
    sharedPreferences: sharedPreferences,
  );

  runApp(MainApp(todoRepository: todoRepository));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.todoRepository});

  final TodoRepositoryImpl todoRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GenUI Demo',
      home: TodoConfigWidget(
        repository: TodoRepositoryImpl(sharedPreferences: sharedPreferences),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.todoRepository});

  final TodoRepositoryImpl todoRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GenUI Demo')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to GenUI Demo',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        TodoConfigWidget(repository: todoRepository),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                'Open Todo App',
                style: TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SnakeGame()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                'Play Snake Game',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
