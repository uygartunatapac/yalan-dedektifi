class WitnessCharacter {
  final String id;
  final String name;
  final String emoji;
  final String role;
  final String systemPrompt;
  final int maxQuestions;

  const WitnessCharacter({
    required this.id,
    required this.name,
    required this.emoji,
    required this.role,
    required this.systemPrompt,
    this.maxQuestions = 5,
  });
}
