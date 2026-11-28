

enum RecommendationPriority {
  high,
  medium,
  low,
}

class ScenarioRecommendation {
  final String scenario;
  final String reason;
  final double averageScore;
  final int sessionCount;
  final RecommendationPriority priority;
  final String actionTip;

  const ScenarioRecommendation({
    required this.scenario,
    required this.reason,
    required this.averageScore,
    required this.sessionCount,
    this.priority = RecommendationPriority.medium,
    this.actionTip = 'Practise this scenario to build consistency.',
  });
}

