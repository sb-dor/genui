import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Direction { up, down, left, right }

class Position {
  final int x;
  final int y;

  const Position(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y;

  @override
  int get hashCode => x.hashCode ^ y.hashCode;

  Position move(Direction direction) {
    switch (direction) {
      case Direction.up:
        return Position(x, y - 1);
      case Direction.down:
        return Position(x, y + 1);
      case Direction.left:
        return Position(x - 1, y);
      case Direction.right:
        return Position(x + 1, y);
    }
  }
}

class SnakeGame extends StatefulWidget {
  const SnakeGame({super.key});

  @override
  State<SnakeGame> createState() => _SnakeGameState();
}

class _SnakeGameState extends State<SnakeGame> {
  static const int gridSize = 20;
  static const double cellSize = 20.0;

  List<Position> snake = [const Position(10, 10)];
  Position food = const Position(15, 15);
  Direction direction = Direction.right;
  Direction nextDirection = Direction.right;
  bool isPlaying = false;
  bool gameOver = false;
  int score = 0;
  int highScore = 0;
  Timer? gameTimer;

  final Random random = Random();

  @override
  void initState() {
    super.initState();
    _loadHighScore();
    _generateFood();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadHighScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      highScore = prefs.getInt('high_score') ?? 0;
    });
  }

  Future<void> _saveHighScore() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('high_score', highScore);
  }

  void _updateHighScore() {
    if (score > highScore) {
      setState(() {
        highScore = score;
      });
      _saveHighScore();
    }
  }

  void _generateFood() {
    Position newFood;
    do {
      newFood = Position(random.nextInt(gridSize), random.nextInt(gridSize));
    } while (snake.contains(newFood));
    food = newFood;
  }

  void _startGame() {
    setState(() {
      isPlaying = true;
      gameOver = false;
      snake = [const Position(10, 10)];
      direction = Direction.right;
      nextDirection = Direction.right;
      score = 0;
      _generateFood();
    });

    gameTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (mounted) {
        _moveSnake();
      }
    });
  }

  void _moveSnake() {
    setState(() {
      direction = nextDirection;
      final head = snake.first.move(direction);

      // Check wall collision
      if (head.x < 0 ||
          head.x >= gridSize ||
          head.y < 0 ||
          head.y >= gridSize) {
        _gameOver();
        return;
      }

      // Check self collision
      if (snake.contains(head)) {
        _gameOver();
        return;
      }

      snake.insert(0, head);

      // Check food collision
      if (head == food) {
        score += 10;
        _generateFood();
      } else {
        snake.removeLast();
      }
    });
  }

  void _gameOver() {
    gameTimer?.cancel();
    _updateHighScore();
    setState(() {
      gameOver = true;
      isPlaying = false;
    });
  }

  void _changeDirection(Direction newDirection) {
    // Prevent reversing into self
    if ((direction == Direction.up && newDirection == Direction.down) ||
        (direction == Direction.down && newDirection == Direction.up) ||
        (direction == Direction.left && newDirection == Direction.right) ||
        (direction == Direction.right && newDirection == Direction.left)) {
      return;
    }
    nextDirection = newDirection;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Snake Game'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'High Score: $highScore',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Score: $score',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent) {
            switch (event.logicalKey) {
              case LogicalKeyboardKey.arrowUp:
                _changeDirection(Direction.up);
                return KeyEventResult.handled;
              case LogicalKeyboardKey.arrowDown:
                _changeDirection(Direction.down);
                return KeyEventResult.handled;
              case LogicalKeyboardKey.arrowLeft:
                _changeDirection(Direction.left);
                return KeyEventResult.handled;
              case LogicalKeyboardKey.arrowRight:
                _changeDirection(Direction.right);
                return KeyEventResult.handled;
              case LogicalKeyboardKey.space:
                if (!isPlaying && !gameOver) {
                  _startGame();
                }
                return KeyEventResult.handled;
            }
          }
          return KeyEventResult.ignored;
        },
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: gridSize * cellSize,
                    height: gridSize * cellSize,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                      color: Colors.white,
                    ),
                    child: CustomPaint(
                      painter: SnakePainter(snake: snake, food: food),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!isPlaying && !gameOver)
                    ElevatedButton(
                      onPressed: _startGame,
                      child: const Text('Start Game'),
                    ),
                  if (gameOver)
                    Column(
                      children: [
                        const Text(
                          'Game Over!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Your Score: $score',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'High Score: $highScore',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: _startGame,
                          child: const Text('Play Again'),
                        ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  const Text(
                    'Use arrow keys to control the snake\nPress SPACE to start/restart',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SnakePainter extends CustomPainter {
  final List<Position> snake;
  final Position food;

  SnakePainter({required this.snake, required this.food});

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / 20; // Assuming square grid

    // Draw snake
    final snakePaint = Paint()..color = Colors.green;
    for (final segment in snake) {
      canvas.drawRect(
        Rect.fromLTWH(
          segment.x * cellSize,
          segment.y * cellSize,
          cellSize,
          cellSize,
        ),
        snakePaint,
      );
    }

    // Draw snake head with different color
    final headPaint = Paint()..color = Colors.green.shade800;
    final head = snake.first;
    canvas.drawRect(
      Rect.fromLTWH(head.x * cellSize, head.y * cellSize, cellSize, cellSize),
      headPaint,
    );

    // Draw food
    final foodPaint = Paint()..color = Colors.red;
    canvas.drawCircle(
      Offset(
        food.x * cellSize + cellSize / 2,
        food.y * cellSize + cellSize / 2,
      ),
      cellSize / 2,
      foodPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
