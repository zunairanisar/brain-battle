class GameQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String? memoryPreview; // Used specifically for Memory Mode sequence preview

  GameQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.memoryPreview,
  });
}