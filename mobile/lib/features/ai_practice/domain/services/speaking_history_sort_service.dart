
import 'package:mobile/features/ai_practice/domain/models/speaking_history_sort.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_session_result.dart';

class SpeakingHistorySortService {
  const SpeakingHistorySortService();

  List<SpeakingSessionResult> sortSessions({
    required List<SpeakingSessionResult> sessions,
    required SpeakingHistorySort sort,
  }) {
    final sortedSessions = List<SpeakingSessionResult>.from(sessions);

    switch (sort) {
      case SpeakingHistorySort.newestFirst:
        sortedSessions.sort(
          (a, b) => b.completedAt.compareTo(a.completedAt),
        );

      case SpeakingHistorySort.oldestFirst:
        sortedSessions.sort(
          (a, b) => a.completedAt.compareTo(b.completedAt),
        );

      case SpeakingHistorySort.highestScore:
        sortedSessions.sort(
          (a, b) => b.metrics.practiceScore.compareTo(
            a.metrics.practiceScore,
          ),
        );

      case SpeakingHistorySort.lowestScore:
        sortedSessions.sort(
          (a, b) => a.metrics.practiceScore.compareTo(
            b.metrics.practiceScore,
          ),
        );

      case SpeakingHistorySort.longestSession:
        sortedSessions.sort(
          (a, b) => b.metrics.durationSeconds.compareTo(
            a.metrics.durationSeconds,
          ),
        );

      case SpeakingHistorySort.mostWords:
        sortedSessions.sort(
          (a, b) => b.metrics.spokenWordCount.compareTo(
            a.metrics.spokenWordCount,
          ),
        );
    }

    return sortedSessions;
  }
}
