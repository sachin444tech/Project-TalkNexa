import 'package:mobile/features/ai_practice/domain/models/speaking_challenge.dart';

class SpeakingGoalAchievementService {
  const SpeakingGoalAchievementService();

  List<SpeakingChallenge> findNewlyCompletedChallenges({
    required List<SpeakingChallenge> previousChallenges,
    required List<SpeakingChallenge> currentChallenges,
  }) {
    final previousStatus = {
      for (final challenge in previousChallenges)
        challenge.id: challenge.isCompleted,
    };

    return currentChallenges.where((challenge) {
      final wasPreviouslyCompleted = previousStatus[challenge.id] ?? false;

      return challenge.isCompleted && !wasPreviouslyCompleted;
    }).toList();
  }
}
