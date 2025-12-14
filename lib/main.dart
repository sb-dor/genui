import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genui_firebase_ai/genui_firebase_ai.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: GenUiApp());
  }
}

class GenUiApp extends StatefulWidget {
  const GenUiApp({super.key});

  @override
  State<GenUiApp> createState() => _GenUiAppState();
}

class _GenUiAppState extends State<GenUiApp> {
  final TextEditingController _textEditingController = TextEditingController();
  late final GenUiConversation _genUiConversation;

  @override
  void initState() {
    super.initState();
    final catalog = CoreCatalogItems.asCatalog();
    final generator = FirebaseAiContentGenerator(catalog: catalog);
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
