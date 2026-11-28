
import 'package:flutter/material.dart';

import 'package:mobile/features/ai_practice/domain/models/scenario_recommendation.dart';
import 'package:mobile/features/ai_practice/domain/models/speaking_session_result.dart';
import 'package:mobile/features/ai_practice/domain/services/scenario_recommendation_service.dart';

class ScenarioRecommendationsCard extends StatelessWidget {
  final List<SpeakingSessionResult> sessions;

  const ScenarioRecommendationsCard({
    super.key,
    required this.sessions,
  });

  @override
  Widget build(BuildContext context) {
    const recommendationService = ScenarioRecommendationService();

    final recommendations =
        recommendationService.generateRecommendations(sessions);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  size: 25,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Recommended for You',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Discover what you should practise next.',
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            if (recommendations.isEmpty)
              const Text(
                'Great work! You are building consistency across all available scenarios.',
                style: TextStyle(fontSize: 14),
              ),
            ...recommendations.map(
              (recommendation) => _RecommendationItem(
                recommendation: recommendation,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationItem extends StatelessWidget {
  final ScenarioRecommendation recommendation;

  const _RecommendationItem({
    required this.recommendation,
  });

  IconData _getScenarioIcon(String scenario) {
    switch (scenario.toLowerCase()) {
      case 'job interview':
        return Icons.work_outline_rounded;
      case 'travel':
        return Icons.flight_takeoff_rounded;
      case 'college':
        return Icons.school_outlined;
      case 'daily life':
        return Icons.wb_sunny_outlined;
      case 'role play':
        return Icons.theater_comedy_rounded;
      default:
        return Icons.record_voice_over_rounded;
    }
  }

  Color _getPriorityColor() {
    switch (recommendation.priority) {
      case RecommendationPriority.high:
        return const Color(0xFFDC2626);
      case RecommendationPriority.medium:
        return const Color(0xFFD97706);
      case RecommendationPriority.low:
        return const Color(0xFF16A34A);
    }
  }

  String _getPriorityLabel() {
    switch (recommendation.priority) {
      case RecommendationPriority.high:
        return 'HIGH PRIORITY';
      case RecommendationPriority.medium:
        return 'MEDIUM PRIORITY';
      case RecommendationPriority.low:
        return 'LOW PRIORITY';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final priorityColor = _getPriorityColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getScenarioIcon(recommendation.scenario),
              color: colorScheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recommendation.scenario,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 7),

                // Recommendation priority.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getPriorityLabel(),
                    style: TextStyle(
                      color: priorityColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  recommendation.reason,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),

                if (recommendation.sessionCount > 0) ...[
                  const SizedBox(height: 7),
                  Text(
                    '${recommendation.sessionCount} sessions • '
                    'Average practice score: '
                    '${recommendation.averageScore.round()}/100',
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                // Personalized action tip.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.tips_and_updates_outlined,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        recommendation.actionTip,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
