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
      print('Error sending message: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    final catalog = CoreCatalogItems.asCatalog().copyWith([mealsCard]);
    final generator = FirebaseAiContentGenerator(
      catalog: catalog,
      systemInstruction: '''
      You are a meal planning assistant that creates personalized whole-food meal plans.
      
      When the user requests a meal plan, you MUST respond using the MealsCard component.
      
      Important instructions:
      1. Generate 3-5 meals for the requested time period (breakfast, lunch, dinner, snacks)
      2. Each meal must include:
         - A unique id (use format: meal_1, meal_2, etc.)
         - A descriptive name (3-40 characters)
         - A brief description of the meal (10-120 characters)
         - An imageUrl using: https://loremflickr.com/800/600/[food_name] (replace [food_name] with the main ingredient, use hyphens for multiple words like "grilled-chicken")
         - A price field (you can use estimated cost in dollars, e.g., 8.5, 12.0)
         - A list of 2-5 main ingredients (each 2-20 characters)
         - Optional: isVegetarian (boolean)
         - Optional: rating (1-5)
      
      3. The title should describe the meal plan type (e.g., "High Protein Meal Plan", "Vegetarian Daily Meals")
      
      Example structure you should generate:
      {
        "title": "Balanced Daily Meal Plan",
        "meals": [
          {
            "id": "meal_1",
            "name": "Greek Yogurt Bowl",
            "description": "Protein-rich breakfast with fresh berries and granola",
            "imageUrl": "https://loremflickr.com/800/600/yogurt-bowl",
            "price": 6.5,
            "ingredients": ["Greek Yogurt", "Blueberries", "Almonds", "Honey"],
            "isVegetarian": true,
            "rating": 4.5
          }
        ]
      }
      
      Always respond with a MealsCard containing the complete meal plan.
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
      appBar: AppBar(title: Text("Meal Plan Generator"), forceMaterialTransparency: true),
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
                        'Ask me to create a meal plan!\n\nTry: "Create a high protein meal plan for today"',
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
                        hintText: "Ask for a meal plan...",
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

final _schema = S.object(
  description: 'Meal section for plan of meals',
  properties: {
    'title': S.string(description: 'Section title shown at the top', minLength: 3, maxLength: 40),
    'meals': S.list(
      description: 'List of meals to display as cards',
      minItems: 3,
      maxItems: 5,
      items: S.object(
        properties: {
          'id': S.string(description: 'Unique meal identifier'),
          'name': S.string(description: 'Meal name', minLength: 3, maxLength: 40),
          'description': S.string(
            description: 'Short meal description',
            minLength: 10,
            maxLength: 120,
          ),
          'imageUrl': S.string(description: 'Public food image URL', format: 'uri'),
          'price': S.number(description: 'Meal cost estimate', minimum: 1),
          'ingredients': S.list(
            description: 'Ingredients list shown as chips',
            minItems: 2,
            maxItems: 5,
            items: S.string(minLength: 2, maxLength: 20),
          ),
          'isVegetarian': S.boolean(description: 'Vegetarian badge'),
          'rating': S.number(description: 'Customer rating', minimum: 1, maximum: 5),
        },
        required: ['id', 'name', 'description', 'imageUrl', 'price', 'ingredients'],
      ),
    ),
  },
  required: ['title', 'meals'],
);

final mealsCard = CatalogItem(
  name: 'MealsCard',
  dataSchema: _schema,
  widgetBuilder: (data) {
    final json = data as Map<String, Object?>;

    final title = json['title'] as String;
    final meals = (json['meals'] as List<dynamic>).cast<Map<String, Object?>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: Theme.of(
              data.buildContext,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: meals.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final meal = meals[index];
              return _MealCard(
                meal: meal,
                onTap: () => data.dispatchEvent(UiEvent.fromMap({'mealId': meal['id']})),
              );
            },
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  },
);

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.onTap});

  final Map<String, Object?> meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = meal['name'] as String;
    final description = meal['description'] as String? ?? '';
    final imageUrl = meal['imageUrl'] as String;
    final price = meal['price'];
    final ingredients = (meal['ingredients'] as List).cast<String>();
    final isVegetarian = meal['isVegetarian'] as bool? ?? false;
    final rating = meal['rating'] as num?;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 200,
        child: Card(
          clipBehavior: Clip.antiAlias,
          elevation: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          child: Icon(Icons.restaurant, size: 50),
                        );
                      },
                    ),
                  ),
                  if (isVegetarian)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '🌱 VEG',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (description.isNotEmpty) ...[
                      SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: ingredients
                      .take(3)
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
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$$price',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                    if (rating != null)
                      Row(
                        children: [
                          Icon(Icons.star, size: 16, color: Colors.amber),
                          SizedBox(width: 2),
                          Text(rating.toStringAsFixed(1), style: TextStyle(fontSize: 12)),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
