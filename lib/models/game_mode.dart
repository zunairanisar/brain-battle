import 'package:flutter/material.dart';

enum GameType { math, pattern, memory, logic }

enum Difficulty { easy, medium, hard }

extension GameTypeExtension on GameType {
  String get title {
    switch (this) {
      case GameType.math:
        return 'Math Challenge';
      case GameType.pattern:
        return 'Pattern Challenge';
      case GameType.memory:
        return 'Memory Challenge';
      case GameType.logic:
        return 'Logic Challenge';
    }
  }

  String get description {
    switch (this) {
      case GameType.math:
        return 'Solve mental arithmetic problems quickly';
      case GameType.pattern:
        return 'Identify sequence patterns and missing numbers';
      case GameType.memory:
        return 'Memorize sequences and recall them accurately';
      case GameType.logic:
        return 'Test your deduction and logical reasoning';
    }
  }

  IconData get icon {
    switch (this) {
      case GameType.math:
        return Icons.calculate_rounded;
      case GameType.pattern:
        return Icons.grid_view_rounded;
      case GameType.memory:
        return Icons.psychology_rounded;
      case GameType.logic:
        return Icons.extension_rounded;
    }
  }

  Color get color {
    switch (this) {
      case GameType.math:
        return const Color(0xFF6366F1); // Indigo
      case GameType.pattern:
        return const Color(0xFFEC4899); // Pink
      case GameType.memory:
        return const Color(0xFF10B981); // Emerald
      case GameType.logic:
        return const Color(0xFFF59E0B); // Amber
    }
  }
}

extension DifficultyExtension on Difficulty {
  String get title {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
    }
  }

  int get timeInSeconds {
    switch (this) {
      case Difficulty.easy:
        return 15;
      case Difficulty.medium:
        return 12;
      case Difficulty.hard:
        return 10;
    }
  }

  double get scoreMultiplier {
    switch (this) {
      case Difficulty.easy:
        return 1.0;
      case Difficulty.medium:
        return 1.5;
      case Difficulty.hard:
        return 2.0;
    }
  }

  Color get color {
    switch (this) {
      case Difficulty.easy:
        return const Color(0xFF10B981);
      case Difficulty.medium:
        return const Color(0xFFF59E0B);
      case Difficulty.hard:
        return const Color(0xFFEF4444);
    }
  }
}