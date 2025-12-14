import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genui_firebase_ai/genui_firebase_ai.dart';
import 'package:genui_project/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
  final _surfaceIds = <String>[];

  void _onSurfacesAdded(SurfaceAdded update) {
    setState(() {
      _surfaceIds.add(update.surfaceId);
    });
  }

  void _onSurfacesDeleted(SurfaceRemoved remove) {
    setState(() {
      _surfaceIds.remove(remove.surfaceId);
    });
  }

  Future<void> _sendMessage(final String message) async {
    final msg = message.trim();
    if (msg.isEmpty) return;
    return await _genUiConversation.sendRequest(UserMessage.text(msg));
  }

  @override
  void initState() {
    super.initState();
    final catalog = CoreCatalogItems.asCatalog();
    final generator = FirebaseAiContentGenerator(
      catalog: catalog,
      systemInstruction: '''
        You are an expert in creating personalized meal plans using **only** whole food ingredients.
        No processed foods, supplements, or restaurant meals. Each meal plan should include 3 to 5 different meals per day,
        each with detailed ingredients and portion sizes.
        When I send you a message, generate new UI that displays the meal plan with any specific image from internet (do not take random picture urls, only real ones!) you create in response.
        
        PS: For getting images url you can use "https://loremflickr.com/800/600/name_of_the_food" url
        Set your generating meal's name should be inside "name_of_the_food"
        For example if the food's name is "burger" url should look like: "https://loremflickr.com/800/600/burger"
      ''',
    );
    _genUiConversation = GenUiConversation(
      contentGenerator: generator,
      genUiManager: GenUiManager(catalog: catalog),
      onSurfaceAdded: _onSurfacesAdded,
      onSurfaceDeleted: _onSurfacesDeleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("GenUI test"),
        forceMaterialTransparency: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _surfaceIds.length,
              itemBuilder: (context, index) {
                final id = _surfaceIds[index];
                return GenUiSurface(host: _genUiConversation.host, surfaceId: id);
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textEditingController,
                      decoration: InputDecoration(hintText: "Enter a message"),
                    ),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () async {
                      await _sendMessage(_textEditingController.text.trim());
                      _textEditingController.clear();
                    },
                    child: Text("Send"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
