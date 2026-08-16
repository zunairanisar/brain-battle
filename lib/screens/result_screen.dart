import 'package:flutter/material.dart';
import 'package:brain_battle/models/game_mode.dart';
import 'package:brain_battle/services/storage_service.dart';
import 'package:brain_battle/screens/game_screen.dart';
import 'package:brain_battle/screens/home_screen.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int correctAnswers;
  final int wrongAnswers;
  final int totalQuestions;
  final GameType gameType;
  final Difficulty difficulty;

  const ResultScreen({
    super.key,
    required this.score,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.totalQuestions,
    required this.gameType,
    required this.difficulty,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  int _bestScore = 0;
  bool _isNewHighScore = false;

  @override
  void initState() {
    super.initState();
    _saveAndLoadScore();
  }

  Future<void> _saveAndLoadScore() async {
    final storage = await StorageService.init();
    final currentBest = storage.getHighScore(widget.gameType);

    if (widget.score > currentBest) {
      await storage.saveHighScore(widget.gameType, widget.score);
      setState(() {
        _isNewHighScore = true;
        _bestScore = widget.score;
      });
    } else {
      setState(() {
        _bestScore = currentBest;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accuracy = ((widget.correctAnswers / widget.totalQuestions) * 100).toInt();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Icon(
                _isNewHighScore ? Icons.emoji_events_rounded : Icons.stars_rounded,
                size: 80,
                color: _isNewHighScore ? const Color(0xFFF59E0B) : const Color(0xFF6366F1),
              ),
              const SizedBox(height: 12),
              Text(
                _isNewHighScore ? 'NEW HIGH SCORE!' : 'GAME OVER',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    const Text('Total Score', style: TextStyle(fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.score}',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF6366F1),
                      ),
                    ),
                    const Divider(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(title: 'Correct', value: '${widget.correctAnswers}', color: Colors.green),
                        _StatItem(title: 'Wrong', value: '${widget.wrongAnswers}', color: Colors.red),
                        _StatItem(title: 'Accuracy', value: '$accuracy%', color: Colors.blue),
                      ],
                    ),
                    const Divider(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 8),
                        Text(
                          'Personal Best: $_bestScore',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 32),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GameScreen(
                        gameType: widget.gameType,
                        difficulty: widget.difficulty,
                      ),
                    ),
                  );
                },
                child: const Text('PLAY AGAIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  side: const BorderSide(color: Color(0xFF6366F1)),
                ),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (route) => false,
                  );
                },
                child: const Text('HOME MENU', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6366F1))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatItem({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}