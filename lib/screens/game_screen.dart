import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_state.dart';
import '../services/storage_service.dart';
import '../widgets/plinko_board.dart';
import '../widgets/ball.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameState _gameState;
  final List<Ball> _balls = [];
  late AnimationController _dropController;
  Timer? _gameTimer;
  int _currentScore = 0;
  int _ballsDropped = 0;
  final int _totalBalls = 10;

  @override
  void initState() {
    super.initState();
    _gameState = GameState(
      score: 0,
      ballsRemaining: _totalBalls,
      isGameActive: true,
    );
    _dropController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _startNewGame();
  }

  void _startNewGame() {
    setState(() {
      _currentScore = 0;
      _ballsDropped = 0;
      _balls.clear();
      _gameState = GameState(
        score: 0,
        ballsRemaining: _totalBalls,
        isGameActive: true,
      );
    });
  }

  void _dropBall() {
    if (_ballsDropped >= _totalBalls || !_gameState.isGameActive) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _ballsDropped++;
      _gameState = _gameState.copyWith(
        ballsRemaining: _totalBalls - _ballsDropped,
      );
      _balls.add(Ball(
        id: _ballsDropped,
        x: 0.5,
        y: 0.0,
      ));
    });

    _dropController.forward().then((_) {
      _dropController.reset();
    });

    StorageService.incrementTotalBalls();
  }

  void _onBallLanded(int slot, int points) {
    setState(() {
      _currentScore += points;
      _gameState = _gameState.copyWith(score: _currentScore);
      _gameState.recentScores.add(points);
      if (_gameState.recentScores.length > 5) {
        _gameState.recentScores.removeAt(0);
      }
    });

    HapticFeedback.heavyImpact();
    StorageService.setHighScore(_currentScore);

    if (_ballsDropped >= _totalBalls && _balls.isEmpty) {
      _endGame();
    }
  }

  void _onBallRemoved(int ballId) {
    setState(() {
      _balls.removeWhere((ball) => ball.id == ballId);
    });

    if (_ballsDropped >= _totalBalls && _balls.isEmpty) {
      _endGame();
    }
  }

  void _endGame() {
    setState(() {
      _gameState = _gameState.copyWith(isGameActive: false);
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _showGameOverDialog();
      }
    });
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Game Over!',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Final Score: $_currentScore',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<int>(
              future: StorageService.getHighScore(),
              builder: (context, snapshot) {
                final highScore = snapshot.data ?? 0;
                return Text(
                  'High Score: $highScore',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text(
              'Home',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _startNewGame();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD700),
            ),
            child: const Text(
              'Play Again',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _dropController.dispose();
    _gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0F0F1E),
              const Color(0xFF1A1A2E),
              const Color(0xFF16213E),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    Column(
                      children: [
                        const Text(
                          'Score',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '$_currentScore',
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text(
                          'Balls',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${_gameState.ballsRemaining}',
                          style: const TextStyle(
                            color: Color(0xFFFF6B6B),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    PlinkoBoard(
                      balls: _balls,
                      onBallLanded: _onBallLanded,
                      onBallRemoved: _onBallRemoved,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton(
                    onPressed: _gameState.isGameActive &&
                            _ballsDropped < _totalBalls
                        ? _dropBall
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gameState.isGameActive &&
                              _ballsDropped < _totalBalls
                          ? const Color(0xFFFFD700)
                          : Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                    ),
                    child: Text(
                      _ballsDropped >= _totalBalls
                          ? 'Game Over'
                          : 'Drop Ball',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
