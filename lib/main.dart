import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:genui/genui.dart';
import 'package:genui_firebase_ai/genui_firebase_ai.dart';
import 'package:genui_project/firebase_options.dart';
import 'package:json_schema_builder/json_schema_builder.dart';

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
  bool _isLoading = false;
  String? _errorMessage;

  void _onSurfacesAdded(SurfaceAdded update) {
    setState(() {
      _surfaceIds.add(update.surfaceId);
      _isLoading = false;
      _errorMessage = null;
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

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _genUiConversation.sendRequest(UserMessage.text(msg));
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error: ${e.toString()}';
      });
      log('Error sending message: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    final catalog = CoreCatalogItems.asCatalog().copyWith([mealsCard]);
    final generator = FirebaseAiContentGenerator(
      catalog: catalog,
      systemInstruction: '''
      You are a helpful meal planning assistant.
      
      When the user asks for meal ideas or a meal plan, respond using the MealsCard component.
      
      Generate 3 simple meals with:
      - id: use "meal_1", "meal_2", "meal_3"
      - name: short meal name (like "Oatmeal" or "Grilled Chicken")
      - imageUrl: use https://loremflickr.com/800/600/food (always use this exact URL)
      - ingredients: list 2-3 simple ingredients
      
      Example:
      {
        "title": "Today's Meals",
        "meals": [
          {
            "id": "meal_1",
            "name": "Oatmeal Bowl",
            "imageUrl": "https://loremflickr.com/800/600/food",
            "ingredients": ["Oats", "Banana", "Honey"]
          }
        ]
      }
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
      appBar: AppBar(title: Text("Meal Planner"), forceMaterialTransparency: true),
      body: Column(
        children: [
          if (_errorMessage != null)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              color: Colors.red.shade100,
              child: Text(_errorMessage!, style: TextStyle(color: Colors.red.shade900)),
            ),
          Expanded(
            child: _surfaceIds.isEmpty && !_isLoading
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Ask me for meal ideas!\n\nTry: "Give me 3 meal ideas"',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _surfaceIds.length,
                    itemBuilder: (context, index) {
                      final id = _surfaceIds[index];
                      return GenUiSurface(host: _genUiConversation.host, surfaceId: id);
                    },
                  ),
          ),
          if (_isLoading) Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textEditingController,
                      decoration: InputDecoration(
                        hintText: "Ask for meal ideas...",
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (value) async {
                        if (!_isLoading) {
                          await _sendMessage(value);
                          _textEditingController.clear();
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () async {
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

// Simplified schema - only essential fields
final _schema = S.object(
  properties: {
    'title': S.string(minLength: 3, maxLength: 30),
    'meals': S.list(
      minItems: 3,
      maxItems: 3,
      items: S.object(
        properties: {
          'id': S.string(),
          'name': S.string(minLength: 3, maxLength: 30),
          'imageUrl': S.string(format: 'uri'),
          'ingredients': S.list(
            minItems: 2,
            maxItems: 3,
            items: S.string(minLength: 2, maxLength: 15),
          ),
        },
        required: ['id', 'name', 'imageUrl', 'ingredients'],
      ),
    ),
  },
  required: ['title', 'meals'],
);

final mealsCard = CatalogItem(
  name: 'MealsCard',
  dataSchema: _schema,
  widgetBuilder: (context) {
    final json = context.data as Map<String, Object?>;
    final title = json['title'] as String;
    final meals = (json['meals'] as List<dynamic>).cast<Map<String, Object?>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            title,
            style: Theme.of(
              context.buildContext,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: meals.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final meal = meals[index];
              return _MealCard(meal: meal);
            },
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  },
);

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal});

  final Map<String, Object?> meal;

  @override
  Widget build(BuildContext context) {
    final name = meal['name'] as String;
    final imageUrl = meal['imageUrl'] as String;
    final ingredients = (meal['ingredients'] as List).cast<String>();

    return SizedBox(
      width: 160,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade300,
                    child: Icon(Icons.restaurant, size: 40),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: ingredients
                    .map(
                      (i) => Chip(
                        label: Text(i, style: const TextStyle(fontSize: 10)),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
