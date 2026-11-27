
import 'package:mobile/features/ai_practice/domain/models/speaking_session_comparison.dart';

class SpeakingSessionComparisonService {
  const SpeakingSessionComparisonService();

  String getScoreSummary(SpeakingSessionComparison comparison) {
    final difference = comparison.scoreDifference;

    if (difference > 0) {
      return 'Your Practice Engagement Score improved by '
          '${difference.toStringAsFixed(1)} points.';
    }

    if (difference < 0) {
      return 'Your Practice Engagement Score decreased by '
          '${difference.abs().toStringAsFixed(1)} points.';
    }

    return 'Your Practice Engagement Score remained the same.';
  }

  String getWordSummary(SpeakingSessionComparison comparison) {
    final difference = comparison.wordDifference;

    if (difference > 0) {
      return 'You spoke $difference more words in your latest session.';
    }

    if (difference < 0) {
      return 'You spoke ${difference.abs()} fewer words in your latest session.';
    }

    return 'You spoke the same number of words in both sessions.';
  }

  String getTurnSummary(SpeakingSessionComparison comparison) {
    final difference = comparison.turnDifference;

    if (difference > 0) {
      return 'You completed $difference more speaking turns.';
    }

    if (difference < 0) {
      return 'You completed ${difference.abs()} fewer speaking turns.';
    }

    return 'Your speaking turn count remained the same.';
  }

  String getDurationSummary(SpeakingSessionComparison comparison) {
    final difference = comparison.durationDifference;

    final minutes = difference.abs() ~/ 60;
    final seconds = difference.abs() % 60;

    final duration = minutes > 0
        ? '$minutes min $seconds sec'
        : '$seconds seconds';

    if (difference > 0) {
      return 'You practised $duration longer in your latest session.';
    }

    if (difference < 0) {
      return 'You practised $duration less in your latest session.';
    }

    return 'Your practice duration remained the same.';
  }
}
