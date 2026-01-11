import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/achievement.dart';
import '../services/storage_service.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  List<Achievement> _achievements = [];

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    final highScore = await StorageService.getHighScore();
    final totalBalls = await StorageService.getTotalBalls();
    await StorageService.getTotalWins(); // Для будущего использования

    setState(() {
      _achievements = [
        Achievement(
          id: 'first_ball',
          title: 'First Drop',
          description: 'Drop your first ball',
          icon: '🎯',
          unlocked: totalBalls >= 1,
          targetValue: 1,
          currentValue: totalBalls,
        ),
        Achievement(
          id: 'ball_master',
          title: 'Ball Master',
          description: 'Drop 50 balls',
          icon: '🏀',
          unlocked: totalBalls >= 50,
          targetValue: 50,
          currentValue: totalBalls,
        ),
        Achievement(
          id: 'century',
          title: 'Century Club',
          description: 'Score 100 points in a single game',
          icon: '💯',
          unlocked: highScore >= 100,
          targetValue: 100,
          currentValue: highScore,
        ),
        Achievement(
          id: 'high_roller',
          title: 'High Roller',
          description: 'Score 200 points in a single game',
          icon: '🌟',
          unlocked: highScore >= 200,
          targetValue: 200,
          currentValue: highScore,
        ),
        Achievement(
          id: 'perfectionist',
          title: 'Perfectionist',
          description: 'Score 300 points in a single game',
          icon: '👑',
          unlocked: highScore >= 300,
          targetValue: 300,
          currentValue: highScore,
        ),
        Achievement(
          id: 'veteran',
          title: 'Veteran',
          description: 'Drop 200 balls total',
          icon: '🎖️',
          unlocked: totalBalls >= 200,
          targetValue: 200,
          currentValue: totalBalls,
        ),
      ];
    });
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
              const Color(0xFF1A1A2E),
              const Color(0xFF16213E),
              const Color(0xFF0F0F1E),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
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
                    const Expanded(
                      child: Text(
                        'Achievements',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: _achievements.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFFFD700),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _achievements.length,
                        itemBuilder: (context, index) {
                          return _buildAchievementCard(_achievements[index]);
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.settings,
                        color: Color(0xFFFFD700),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          _showSettingsDialog();
                        },
                        child: const Text(
                          'Settings',
                          style: TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAchievementCard(Achievement achievement) {
    final progress = (achievement.currentValue / achievement.targetValue)
        .clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: achievement.unlocked
            ? const Color(0xFFFFD700).withOpacity(0.15)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: achievement.unlocked
              ? const Color(0xFFFFD700)
              : Colors.white24,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: achievement.unlocked
                  ? const Color(0xFFFFD700).withOpacity(0.3)
                  : Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                achievement.icon,
                style: const TextStyle(fontSize: 36),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        achievement.title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: achievement.unlocked
                              ? const Color(0xFFFFD700)
                              : Colors.white,
                        ),
                      ),
                    ),
                    if (achievement.unlocked)
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFFFFD700),
                        size: 24,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  achievement.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    achievement.unlocked
                        ? const Color(0xFFFFD700)
                        : const Color(0xFF4ECDC4),
                  ),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: 8),
                Text(
                  '${achievement.currentValue} / ${achievement.targetValue}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.volume_up, color: Colors.white70),
              title: const Text(
                'Sound Effects',
                style: TextStyle(color: Colors.white),
              ),
              trailing: Switch(
                value: true,
                onChanged: (value) {},
                activeThumbColor: const Color(0xFFFFD700),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.vibration, color: Colors.white70),
              title: const Text(
                'Vibration',
                style: TextStyle(color: Colors.white),
              ),
              trailing: Switch(
                value: true,
                onChanged: (value) {},
                activeThumbColor: const Color(0xFFFFD700),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
