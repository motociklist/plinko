import 'dart:math';
import 'package:flutter/material.dart';
import 'ball.dart';

class PlinkoBoard extends StatefulWidget {
  final List<Ball> balls;
  final Function(int slot, int points) onBallLanded;
  final Function(int ballId) onBallRemoved;

  const PlinkoBoard({
    super.key,
    required this.balls,
    required this.onBallLanded,
    required this.onBallRemoved,
  });

  @override
  State<PlinkoBoard> createState() => _PlinkoBoardState();
}

class _PlinkoBoardState extends State<PlinkoBoard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final Random _random = Random();
  final int _rows = 9;
  final int _slots = 9;
  final List<_BallState> _activeBalls = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..repeat();
    _animationController.addListener(_update);
  }

  void _update() {
    if (!mounted) return;
    setState(() {
      for (var ballState in List<_BallState>.from(_activeBalls)) {
        ballState.update(0.016);
        if (ballState.ball.y > 0.98 && ballState.ball.isActive) {
          _checkBallLanded(ballState);
        }
      }
    });
  }

  void _checkBallLanded(_BallState ballState) {
    if (!ballState.ball.isActive) return;

    final ball = ballState.ball;
    if (ball.y > 0.98) {
      final slot =
          ((ball.x - 0.05) / 0.9 * _slots).round().clamp(0, _slots - 1);
      final points = _calculatePoints(slot);

      widget.onBallLanded(slot, points);
      ballState.ball = ballState.ball.copyWith(isActive: false);

      Future.delayed(const Duration(milliseconds: 300), () {
        widget.onBallRemoved(ballState.ball.id);
        _activeBalls.remove(ballState);
      });
    }
  }

  int _calculatePoints(int slot) {
    // Центральные слоты дают 2 очка, края дают 10 очков
    final center = _slots ~/ 2;
    final distance = (slot - center).abs();
    return (2 + distance * 2).clamp(2, 10);
  }

  @override
  void didUpdateWidget(PlinkoBoard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Добавляем новые шары
    for (var ball in widget.balls) {
      if (!_activeBalls.any((bs) => bs.ball.id == ball.id)) {
        _activeBalls.add(_BallState(
          ball: ball.copyWith(
            x: 0.5 +
                (_random.nextDouble() - 0.5) *
                    0.15, // Увеличен разброс начальной позиции
          ),
        ));
      }
    }

    // Удаляем шары, которых больше нет
    _activeBalls
        .removeWhere((bs) => !widget.balls.any((b) => b.id == bs.ball.id));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PlinkoPainter(
        rows: _rows,
        slots: _slots,
        balls: _activeBalls.map((bs) => bs.ball).toList(),
      ),
      child: Container(),
    );
  }
}

class _BallState {
  Ball ball;
  double lastBounceTime = 0;
  static final Random _random = Random();

  _BallState({required this.ball});

  void update(double dt) {
    ball.update(dt);

    // Отскоки от стен с затуханием - МАКСИМАЛЬНО плавные
    if (ball.x < 0.05) {
      // Максимально плавное приближение к стене
      final targetX = 0.05;
      ball.x = ball.x * 0.4 + targetX * 0.6; // Больше вес старой позиции

      // Максимально плавное изменение скорости при отскоке от стены (отскок вправо)
      final oldVx = ball.vx;
      final newVx = ball.vx.abs() * 0.6; // Увеличена скорость отскока
      ball.vx = oldVx * 0.6 +
          newVx * 0.4; // Меньше интерполяции для более четкого отскока
    } else if (ball.x > 0.95) {
      // Максимально плавное приближение к стене
      final targetX = 0.95;
      ball.x = ball.x * 0.4 + targetX * 0.6; // Больше вес старой позиции

      // Максимально плавное изменение скорости при отскоке от стены (отскок влево)
      final oldVx = ball.vx;
      final newVx = -ball.vx.abs() * 0.6; // Увеличена скорость отскока
      ball.vx = oldVx * 0.6 +
          newVx * 0.4; // Меньше интерполяции для более четкого отскока
    }

    // Отскоки от пегов (треугольная форма)
    final pegSize = 0.022;
    final rowHeight = 0.85 / 9;
    final centerX = 0.5;

    for (int row = 0; row < 9; row++) {
      final yPos = 0.1 + row * rowHeight;
      final pegsInRow = row + 1; // Треугольная форма: 1, 2, 3, ..., 9

      // Расположение пегов по центру с равномерным распределением
      final spacing = min(0.75 / pegsInRow, 0.08); // Максимальная ширина 0.75
      final startX = centerX - (pegsInRow - 1) * spacing / 2;

      for (int peg = 0; peg < pegsInRow; peg++) {
        final xPos = startX + peg * spacing;

        final dx = ball.x - xPos;
        final dy = ball.y - yPos;
        final dist = sqrt(dx * dx + dy * dy);

        if (dist < pegSize * 2.2 && ball.y > yPos - pegSize && ball.vy > 0) {
          // Нормаль к поверхности пега
          final normalX = dx / (dist + 0.001);
          final normalY = dy / (dist + 0.001);

          // Отражение от пега с добавлением случайности
          final dot = ball.vx * normalX + ball.vy * normalY;

          // Отражение с коэффициентом восстановления - МАКСИМАЛЬНО плавное
          final bounceFactor =
              0.48; // Максимально уменьшен для очень плавных отскоков
          final randomness =
              0.18; // Увеличена случайность для равномерного распределения по всем слотам

          // Максимально плавное изменение скорости при отскоке
          final oldVx = ball.vx;
          final oldVy = ball.vy;

          // Полностью случайное отклонение без смещения к центру
          final newVx = ball.vx -
              2 * dot * normalX * bounceFactor +
              (_random.nextDouble() - 0.5) * randomness;
          final newVy = ball.vy -
              2 * dot * normalY * bounceFactor +
              _random.nextDouble() * 0.1;

          // Максимально плавное ограничение изменения скорости (очень сильная интерполяция)
          final smoothingFactor =
              0.25; // Максимально увеличена доля старой скорости (75% старая, 25% новая)
          ball.vx = oldVx * (1 - smoothingFactor) + newVx * smoothingFactor;
          ball.vy = oldVy * (1 - smoothingFactor) + newVy * smoothingFactor;

          // Минимальная скорость вниз - еще больше уменьшена
          if (ball.vy < 0.15) ball.vy = 0.15;

          // Максимально плавное смещение шара от пега (очень сильная линейная интерполяция)
          final pushDistance = pegSize * 2.1;
          final newX = xPos + normalX * pushDistance;
          final newY = yPos + normalY.abs() * pushDistance;

          // Максимально плавная интерполяция к новой позиции (больше вес старой позиции)
          final positionSmoothing =
              0.35; // Максимально увеличена доля старой позиции (65% старая, 35% новая)
          ball.x = ball.x * (1 - positionSmoothing) + newX * positionSmoothing;
          ball.y = ball.y * (1 - positionSmoothing) + newY * positionSmoothing;

          // Ограничение скорости после отскока для плавности - максимально уменьшено
          final maxBounceSpeed = 0.35;
          final bounceSpeed = sqrt(ball.vx * ball.vx + ball.vy * ball.vy);
          if (bounceSpeed > maxBounceSpeed) {
            ball.vx = (ball.vx / bounceSpeed) * maxBounceSpeed;
            ball.vy = (ball.vy / bounceSpeed) * maxBounceSpeed;
          }

          lastBounceTime = 0;
          break;
        }
      }
    }
  }
}

class _PlinkoPainter extends CustomPainter {
  final int rows;
  final int slots;
  final List<Ball> balls;

  _PlinkoPainter({
    required this.rows,
    required this.slots,
    required this.balls,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Рисуем фон
    final backgroundPaint = Paint()
      ..color = const Color(0xFF0F0F1E)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

    final pegPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final pegShadowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final slotStrokePaint = Paint()
      ..color = const Color(0xFF4ECDC4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Рисуем слоты внизу
    final slotWidth = size.width * 0.9 / slots;
    final slotStartX = size.width * 0.05;
    final slotY = size.height * 0.9;
    final slotHeight = size.height * 0.08;

    for (int i = 0; i < slots; i++) {
      final x = slotStartX + i * slotWidth;
      final rect = Rect.fromLTWH(x, slotY, slotWidth * 0.9, slotHeight);

      // Градиент для слота
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF4ECDC4).withValues(alpha: 0.3),
          const Color(0xFF4ECDC4).withValues(alpha: 0.5),
        ],
      );
      final slotGradientPaint = Paint()..shader = gradient.createShader(rect);
      canvas.drawRect(rect, slotGradientPaint);
      canvas.drawRect(rect, slotStrokePaint);

      // Рисуем очки (центр = 2, края = 10)
      final center = slots ~/ 2;
      final distance = (i - center).abs();
      final points = (2 + distance * 2).clamp(2, 10);
      final textPainter = TextPainter(
        text: TextSpan(
          text: '$points',
          style: TextStyle(
            color: Colors.white,
            fontSize: size.width * 0.04,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x + slotWidth * 0.45 - textPainter.width / 2, slotY + 10),
      );
    }

    // Рисуем пеги треугольной формы
    final rowHeight = size.height * 0.85 / rows;
    final centerX = size.width * 0.5;

    for (int row = 0; row < rows; row++) {
      final yPos = size.height * 0.1 + row * rowHeight;
      final pegsInRow = row + 1; // Треугольная форма: 1, 2, 3, ..., 12

      final spacing = min(size.width * 0.75 / pegsInRow, size.width * 0.08);
      final startX = centerX - (pegsInRow - 1) * spacing / 2;
      final pegRadius = size.width * 0.018;

      for (int peg = 0; peg < pegsInRow; peg++) {
        final xPos = startX + peg * spacing;

        // Тень пега
        canvas.drawCircle(
          Offset(xPos + 2, yPos + 2),
          pegRadius,
          pegShadowPaint,
        );

        // Пег
        canvas.drawCircle(
          Offset(xPos, yPos),
          pegRadius,
          pegPaint,
        );
      }
    }

    // Рисуем шары
    final ballPaint = Paint()
      ..color = const Color(0xFFFF6B6B)
      ..style = PaintingStyle.fill;

    final ballShadowPaint = Paint()
      ..color = const Color(0xFFFF6B6B).withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final ballStrokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var ball in balls) {
      if (!ball.isActive) continue;
      final x = ball.x * size.width;
      final y = ball.y * size.height;
      final radius = size.width * 0.015; // Уменьшен размер шарика

      // Тень шара
      canvas.drawCircle(
        Offset(x + 1, y + 1),
        radius,
        ballShadowPaint,
      );

      // Шар
      canvas.drawCircle(Offset(x, y), radius, ballPaint);
      canvas.drawCircle(Offset(x, y), radius, ballStrokePaint);
    }
  }

  @override
  bool shouldRepaint(_PlinkoPainter oldDelegate) {
    return true;
  }
}
