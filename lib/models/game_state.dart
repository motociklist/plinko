class GameState {
  final int score;
  final int ballsRemaining;
  final bool isGameActive;
  final List<int> recentScores;

  GameState({
    this.score = 0,
    this.ballsRemaining = 10,
    this.isGameActive = false,
    List<int>? recentScores,
  }) : recentScores = recentScores ?? [];

  GameState copyWith({
    int? score,
    int? ballsRemaining,
    bool? isGameActive,
    List<int>? recentScores,
  }) {
    return GameState(
      score: score ?? this.score,
      ballsRemaining: ballsRemaining ?? this.ballsRemaining,
      isGameActive: isGameActive ?? this.isGameActive,
      recentScores: recentScores ?? this.recentScores,
    );
  }
}
