
import 'package:mobile/features/ai_practice/domain/models/speaking_session_result.dart';

class SpeakingSessionExport {
  final String title;
  final String scenario;
  final String difficulty;
  final DateTime completedAt;
  final double practiceScore;
  final int spokenTurnCount;
  final int spokenWordCount;
  final int durationSeconds;

  const SpeakingSessionExport({
    required this.title,
    required this.scenario,
    required this.difficulty,
    required this.completedAt,
    required this.practiceScore,
    required this.spokenTurnCount,
    required this.spokenWordCount,
    required this.durationSeconds,
  });

  factory SpeakingSessionExport.fromSession(
    SpeakingSessionResult session,
  ) {
    return SpeakingSessionExport(
      title: 'TalkNexa Speaking Session Report',
      scenario: session.scenario,
      difficulty: session.difficulty,
      completedAt: session.completedAt,
      practiceScore: session.metrics.practiceScore,
      spokenTurnCount: session.metrics.spokenTurnCount,
      spokenWordCount: session.metrics.spokenWordCount,
      durationSeconds: session.metrics.durationSeconds,
    );
  }
}
