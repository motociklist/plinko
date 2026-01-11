import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _onboardingKey = 'onboarding_completed';
  static const String _scoreKey = 'high_score';
  static const String _totalBallsKey = 'total_balls';
  static const String _totalWinsKey = 'total_wins';

  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> setOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  static Future<int> getHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_scoreKey) ?? 0;
  }

  static Future<void> setHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final currentHigh = await getHighScore();
    if (score > currentHigh) {
      await prefs.setInt(_scoreKey, score);
    }
  }

  static Future<int> getTotalBalls() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalBallsKey) ?? 0;
  }

  static Future<void> incrementTotalBalls() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getTotalBalls();
    await prefs.setInt(_totalBallsKey, current + 1);
  }

  static Future<int> getTotalWins() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalWinsKey) ?? 0;
  }

  static Future<void> incrementTotalWins() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getTotalWins();
    await prefs.setInt(_totalWinsKey, current + 1);
  }
}
