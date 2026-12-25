class SpeakingGoalAchievement {
  final String challengeId;
  final String title;
  final String description;
  final String celebrationMessage;
  final DateTime achievedAt;

  const SpeakingGoalAchievement({
    required this.challengeId,
    required this.title,
    required this.description,
    required this.celebrationMessage,
    required this.achievedAt,
  });
}
