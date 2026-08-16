import 'dart:async';
import 'package:flutter/material.dart';
import 'package:brain_battle/models/game_mode.dart';
import 'package:brain_battle/models/game_question.dart';
import 'package:brain_battle/services/question_generator.dart';
import 'package:brain_battle/services/sound_service.dart';
import 'package:brain_battle/screens/result_screen.dart';

class GameScreen extends StatefulWidget {
  final GameType gameType;
  final Difficulty difficulty;

  const GameScreen({
    super.key,
    required this.gameType,
    required this.difficulty,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<GameQuestion> _questions;
  int _currentIndex = 0;
  int _score = 0;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;

  Timer? _timer;
  late int _timeLeft;

  int? _selectedOption;
  bool _answered = false;

  bool _showMemoryPreview = false;
  Timer? _memoryTimer;

  @override
  void initState() {
    super.initState();
    _questions = QuestionGenerator.generateQuestions(widget.gameType, widget.difficulty);
    _startQuestion();
  }

  void _startQuestion() {
    _answered = false;
    _selectedOption = null;
    _timeLeft = widget.difficulty.timeInSeconds;

    if (widget.gameType == GameType.memory && _questions[_currentIndex].memoryPreview != null) {
      _showMemoryPreview = true;
      _memoryTimer?.cancel();
      _memoryTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showMemoryPreview = false;
          });
          _startTimer();
        }
      });
    } else {
      _showMemoryPreview = false;
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _timer?.cancel();
        _handleTimeOut();
      }
    });
  }

  void _handleTimeOut() {
    if (_answered) return;
    setState(() {
      _answered = true;
      _wrongAnswers++;
    });
    SoundService.playWrong();
    _nextQuestionAfterDelay();
  }

  void _selectOption(int index) {
    if (_answered || _showMemoryPreview) return;

    _timer?.cancel();
    final currentQ = _questions[_currentIndex];
    final isCorrect = index == currentQ.correctIndex;

    setState(() {
      _selectedOption = index;
      _answered = true;
      if (isCorrect) {
        _correctAnswers++;
        int bonus = (_timeLeft * 2);
        _score += (10 * widget.difficulty.scoreMultiplier).toInt() + bonus;
        SoundService.playCorrect();
      } else {
        _wrongAnswers++;
        SoundService.playWrong();
      }
    });

    _nextQuestionAfterDelay();
  }

  void _nextQuestionAfterDelay() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
        });
        _startQuestion();
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              score: _score,
              correctAnswers: _correctAnswers,
              wrongAnswers: _wrongAnswers,
              totalQuestions: _questions.length,
              gameType: widget.gameType,
              difficulty: widget.difficulty,
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _memoryTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentQ = _questions[_currentIndex];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        _timer?.cancel();
        _memoryTimer?.cancel();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.gameType.title),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Text(
                  'Score: $_score',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${_currentIndex + 1}/${_questions.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: widget.difficulty.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.difficulty.title,
                        style: TextStyle(
                          color: widget.difficulty.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 12),

                LinearProgressIndicator(
                  value: _showMemoryPreview
                      ? 1.0
                      : _timeLeft / widget.difficulty.timeInSeconds,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _timeLeft <= 3 ? Colors.red : widget.gameType.color,
                  ),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 24),

                Expanded(
                  flex: 2,
                  child: Container(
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
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_showMemoryPreview) ...[
                              const Text(
                                'Memorize Sequence:',
                                style: TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                currentQ.memoryPreview ?? '',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                  color: Color(0xFF6366F1),
                                ),
                              ),
                            ] else ...[
                              Text(
                                currentQ.prompt,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ]
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Expanded(
                  flex: 3,
                  child: ListView.builder(
                    itemCount: currentQ.options.length,
                    itemBuilder: (context, index) {
                      Color btnColor = isDark ? const Color(0xFF1E293B) : Colors.white;
                      Color textColor = isDark ? Colors.white : Colors.black87;

                      if (_answered) {
                        if (index == currentQ.correctIndex) {
                          btnColor = const Color(0xFF10B981);
                          textColor = Colors.white;
                        } else if (index == _selectedOption) {
                          btnColor = const Color(0xFFEF4444);
                          textColor = Colors.white;
                        }
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: btnColor,
                            foregroundColor: textColor,
                            elevation: 2,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: _answered
                                    ? Colors.transparent
                                    : (isDark ? Colors.white12 : Colors.black12),
                              ),
                            ),
                          ),
                          onPressed: _showMemoryPreview ? null : () => _selectOption(index),
                          child: Text(
                            currentQ.options[index],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}