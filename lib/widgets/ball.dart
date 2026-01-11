import 'dart:math';

class Ball {
  final int id;
  double x;
  double y;
  double vx;
  double vy;
  bool isActive;

  Ball({
    required this.id,
    required this.x,
    required this.y,
    this.vx = 0.0,
    this.vy = 0.0,
    this.isActive = true,
  });

  void update(double dt) {
    if (!isActive) return;
    x += vx * dt;
    y += vy * dt;
    vy += 9.8 * dt * 0.01; // гравитация - замедлена для медленного падения

    // Ограничение максимальной скорости - уменьшено
    final maxSpeed = 0.5;
    final speed = sqrt(vx * vx + vy * vy);
    if (speed > maxSpeed) {
      vx = (vx / speed) * maxSpeed;
      vy = (vy / speed) * maxSpeed;
    }
  }

  Ball copyWith({
    int? id,
    double? x,
    double? y,
    double? vx,
    double? vy,
    bool? isActive,
  }) {
    return Ball(
      id: id ?? this.id,
      x: x ?? this.x,
      y: y ?? this.y,
      vx: vx ?? this.vx,
      vy: vy ?? this.vy,
      isActive: isActive ?? this.isActive,
    );
  }
}
