import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const SnakeApp());

class SnakeApp extends StatelessWidget {
  const SnakeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'dsccevr',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
      ),
      builder: (ctx, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const SnakeGamePage(),
    );
  }
}

class SnakeGamePage extends StatefulWidget {
  const SnakeGamePage({super.key});

  @override
  State<SnakeGamePage> createState() => _SnakeGamePageState();
}

class _SnakeGamePageState extends State<SnakeGamePage> {
  static const int _rows = 20;
  static const int _cols = 20;
  final _rng = Random();
  Timer? _timer;
  List<int> _snake = [45, 65, 85];
  int _food = 125;
  String _dir = 'down';
  bool _running = false;
  bool _gameOver = false;
  int _score = 0;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadBest() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _best = prefs.getInt('snake_best') ?? 0);
  }

  Future<void> _saveBest(int val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('snake_best', val);
  }

  void _startGame() {
    _timer?.cancel();
    setState(() {
      _snake = [45, 65, 85];
      _dir = 'down';
      _score = 0;
      _gameOver = false;
      _running = true;
      _spawnFood();
    });
    _timer = Timer.periodic(const Duration(milliseconds: 175), (_) => _tick());
  }

  void _togglePause() {
    if (_gameOver) return;
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(milliseconds: 175), (_) => _tick());
    }
  }

  void _spawnFood() {
    int next = _rng.nextInt(_rows * _cols);
    while (_snake.contains(next)) {
      next = _rng.nextInt(_rows * _cols);
    }
    _food = next;
  }

  void _setDir(String d) {
    if ((_dir == 'up' && d == 'down') ||
        (_dir == 'down' && d == 'up') ||
        (_dir == 'left' && d == 'right') ||
        (_dir == 'right' && d == 'left')) {
      return;
    }
    _dir = d;
  }

  void _tick() {
    final head = _snake.last;
    int next;
    if (_dir == 'down') {
      next = (head + _cols) % (_rows * _cols);
    } else if (_dir == 'up') {
      next = head - _cols < 0 ? head + (_rows - 1) * _cols : head - _cols;
    } else if (_dir == 'right') {
      next = (head + 1) % _cols == 0 ? head + 1 - _cols : head + 1;
    } else {
      next = head % _cols == 0 ? head + _cols - 1 : head - 1;
    }

    if (_snake.contains(next)) {
      _timer?.cancel();
      setState(() {
        _running = false;
        _gameOver = true;
      });
      return;
    }

    setState(() {
      _snake.add(next);
      if (next == _food) {
        _score += 10;
        if (_score > _best) {
          _best = _score;
          _saveBest(_best);
        }
        _spawnFood();
      } else {
        _snake.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07101E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('dsccevr'),
        actions: [
          IconButton(
            icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
            onPressed: _running || _score > 0 ? _togglePause : _startGame,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('النقاط: $_score',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF34D399))),
                Text('أعلى نتيجة: $_best',
                    style: const TextStyle(fontSize: 16, color: Colors.amber)),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: GestureDetector(
                  onVerticalDragUpdate: (d) {
                    if (d.delta.dy > 0) _setDir('down');
                    if (d.delta.dy < 0) _setDir('up');
                  },
                  onHorizontalDragUpdate: (d) {
                    if (d.delta.dx > 0) _setDir('right');
                    if (d.delta.dx < 0) _setDir('left');
                  },
                  child: Container(
                    margin: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1B31),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _rows * _cols,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _cols,
                      ),
                      itemBuilder: (_, idx) {
                        Color c = Colors.transparent;
                        if (idx == _snake.last) {
                          c = const Color(0xFF34D399);
                        } else if (_snake.contains(idx)) {
                          c = const Color(0xFF10B981);
                        } else if (idx == _food) {
                          c = Colors.redAccent;
                        }
                        return Container(
                          margin: const EdgeInsets.all(1),
                          decoration: BoxDecoration(
                            color: c,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!_running)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ElevatedButton.icon(
                onPressed: _startGame,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(_gameOver ? 'انتهت اللعبة — العب مجدداً' : 'ابدأ اللعب'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                IconButton.filled(
                  onPressed: () => _setDir('up'),
                  icon: const Icon(Icons.keyboard_arrow_up_rounded),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filled(
                      onPressed: () => _setDir('right'),
                      icon: const Icon(Icons.keyboard_arrow_right_rounded),
                    ),
                    const SizedBox(width: 44),
                    IconButton.filled(
                      onPressed: () => _setDir('left'),
                      icon: const Icon(Icons.keyboard_arrow_left_rounded),
                    ),
                  ],
                ),
                IconButton.filled(
                  onPressed: () => _setDir('down'),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
