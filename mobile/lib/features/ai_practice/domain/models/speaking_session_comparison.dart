
import 'package:mobile/features/ai_practice/domain/models/speaking_session_result.dart';

class SpeakingSessionComparison {
  final SpeakingSessionResult previousSession;
  final SpeakingSessionResult latestSession;

  const SpeakingSessionComparison({
    required this.previousSession,
    required this.latestSession,
  });

  double get scoreDifference =>
      latestSession.metrics.practiceScore -
      previousSession.metrics.practiceScore;

  int get wordDifference =>
      latestSession.metrics.spokenWordCount -
      previousSession.metrics.spokenWordCount;

  int get turnDifference =>
      latestSession.metrics.spokenTurnCount -
      previousSession.metrics.spokenTurnCount;

  int get durationDifference =>
      latestSession.metrics.durationSeconds -
      previousSession.metrics.durationSeconds;
}
