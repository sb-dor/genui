import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Demonstrates why `const` optimization doesn't prevent rebuilds
/// when widgets contain stateful listeners like ListenableBuilder
void main() {
  runApp(const MainApp());
}

/// Application state controller that notifies listeners on changes
class ApplicationStateController with ChangeNotifier {
  ///
  ///
  /// Application state
  ///
  ///
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final _applicationState = ApplicationStateController();

  @override
  void dispose() {
    _applicationState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    /// Provides ApplicationState to the widget tree
    /// All descendants can access it via context.read/watch
    return ChangeNotifierProvider.value(
      value: _applicationState,
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Const Keyword Optimization Test')),
      body: ListView(
        children: [
          /// IMPORTANT: Using `const` here does NOT prevent rebuilds
          /// because Profile widget contains ListenableBuilder inside,
          /// which rebuilds on every notifyListeners() call
          const Profile(),

          /// Same applies to Content widget
          const Content(),

          /// Only this widget benefits from `const` optimization
          /// because it has no internal listeners
          const StaticWidget(),
        ],
      ),
    );
  }
}

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  late final ApplicationStateController _controller;

  @override
  void initState() {
    super.initState();
    _controller = context.read<ApplicationStateController>();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,

      /// Child parameter allows optimization of non-changing subtree
      child: const Padding(
        padding: EdgeInsets.all(8.0),
        child: Icon(Icons.person, size: 32),
      ),
      builder: (context, child) {
        /// some other widgets
        return Card(margin: const EdgeInsets.all(16), child: SizedBox());
      },
    );
  }
}

class Content extends StatefulWidget {
  const Content({super.key});

  @override
  State<Content> createState() => _ContentState();
}

class _ContentState extends State<Content> {
  late final ApplicationStateController _controller;

  @override
  void initState() {
    super.initState();
    _controller = context.read<ApplicationStateController>();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      child: const Text(
        'This text never rebuilds thanks to child parameter',
        style: TextStyle(color: Colors.grey),
      ),
      builder: (context, child) {
        /// some widgets
        return Card(margin: const EdgeInsets.all(16), child: SizedBox());
      },
    );
  }
}

/// Example of widget that truly benefits from `const`
/// No listeners inside = never rebuilds when marked const
class StaticWidget extends StatelessWidget {
  const StaticWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Const',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Never rebuilds because there is no listeners inside.',
              style: TextStyle(color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}
