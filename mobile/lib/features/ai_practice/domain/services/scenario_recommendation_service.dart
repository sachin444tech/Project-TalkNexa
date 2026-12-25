import 'package:mobile/features/ai_practice/domain/models/scenario_recommendation.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_session_result.dart';

class ScenarioRecommendationService {
  const ScenarioRecommendationService();

  static const List<String> availableScenarios = [
    'Job Interview',
    'Travel',
    'College',
    'Daily Life',
    'Role Play',
  ];

  List<ScenarioRecommendation> generateRecommendations(
    List<SpeakingSessionResult> sessions,
  ) {
    final recommendations = <ScenarioRecommendation>[];

    final groupedSessions = <String, List<SpeakingSessionResult>>{};

    for (final session in sessions) {
      groupedSessions.putIfAbsent(session.scenario, () => []);
      groupedSessions[session.scenario]!.add(session);
    }

    for (final scenario in availableScenarios) {
      final scenarioSessions = groupedSessions[scenario] ?? [];

      // Scenario has never been practised.
      if (scenarioSessions.isEmpty) {
        recommendations.add(
          ScenarioRecommendation(
            scenario: scenario,
            reason: 'You have not practised this scenario yet.',
            averageScore: 0,
            sessionCount: 0,
            priority: RecommendationPriority.high,
            actionTip: 'Complete your first $scenario speaking session.',
          ),
        );

        continue;
      }

      final averageScore =
          scenarioSessions.fold<double>(
            0,
            (total, session) => total + session.metrics.practiceScore,
          ) /
          scenarioSessions.length;

      final latestSession = scenarioSessions.reduce(
        (a, b) => a.completedAt.isAfter(b.completedAt) ? a : b,
      );

      final daysSincePractice = DateTime.now()
          .difference(latestSession.completedAt)
          .inDays;

      // Low practice engagement.
      if (averageScore < 60) {
        recommendations.add(
          ScenarioRecommendation(
            scenario: scenario,
            reason:
                'Your average Practice Engagement Score is ${averageScore.toStringAsFixed(0)}/100.',
            averageScore: averageScore,
            sessionCount: scenarioSessions.length,
            priority: RecommendationPriority.high,
            actionTip:
                'Try another $scenario session and focus on completing more speaking turns.',
          ),
        );

        continue;
      }

      // Limited practice history.
      if (scenarioSessions.length < 3) {
        recommendations.add(
          ScenarioRecommendation(
            scenario: scenario,
            reason: 'You have practised this scenario only a few times.',
            averageScore: averageScore,
            sessionCount: scenarioSessions.length,
            priority: RecommendationPriority.medium,
            actionTip:
                'Complete two more $scenario sessions to build a stronger practice routine.',
          ),
        );

        continue;
      }

      // Inactive scenario.
      if (daysSincePractice >= 7) {
        recommendations.add(
          ScenarioRecommendation(
            scenario: scenario,
            reason:
                'You have not practised this scenario for $daysSincePractice days.',
            averageScore: averageScore,
            sessionCount: scenarioSessions.length,
            priority: RecommendationPriority.medium,
            actionTip:
                'Return to $scenario practice with a short speaking session today.',
          ),
        );
      }
    }

    // Sort recommendations by priority.
    recommendations.sort((a, b) {
      return a.priority.index.compareTo(b.priority.index);
    });

    // Return up to three recommendations.
    return recommendations.take(3).toList();
  }
}
