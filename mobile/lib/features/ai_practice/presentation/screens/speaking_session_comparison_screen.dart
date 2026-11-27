
import 'package:flutter/material.dart';

import 'package:mobile/features/ai_practice/domain/models/speaking_session_comparison.dart';
import 'package:mobile/features/ai_practice/domain/services/speaking_session_comparison_service.dart';

class SpeakingSessionComparisonScreen extends StatelessWidget {
  final SpeakingSessionComparison comparison;

  const SpeakingSessionComparisonScreen({
    super.key,
    required this.comparison,
  });

  static const Color _primaryColor = Color(0xFF2563EB);
  static const Color _secondaryColor = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    const service = SpeakingSessionComparisonService();

    final previous = comparison.previousSession;
    final latest = comparison.latestSession;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Session Comparison',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Progress',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Compare your speaking practice across two sessions.',
              style: TextStyle(
                color: Color(0xFF64748B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            _buildSessionHeader(
              previous.scenario,
              latest.scenario,
            ),

            const SizedBox(height: 20),

            _buildComparisonCard(
              title: 'Practice Engagement Score',
              icon: Icons.emoji_events_rounded,
              previousValue:
                  previous.metrics.practiceScore.toStringAsFixed(1),
              latestValue:
                  latest.metrics.practiceScore.toStringAsFixed(1),
              difference: comparison.scoreDifference,
              higherIsBetter: true,
            ),

            _buildComparisonCard(
              title: 'Words Spoken',
              icon: Icons.record_voice_over_rounded,
              previousValue:
                  '${previous.metrics.spokenWordCount}',
              latestValue:
                  '${latest.metrics.spokenWordCount}',
              difference: comparison.wordDifference.toDouble(),
              higherIsBetter: true,
            ),

            _buildComparisonCard(
              title: 'Speaking Turns',
              icon: Icons.chat_rounded,
              previousValue:
                  '${previous.metrics.spokenTurnCount}',
              latestValue:
                  '${latest.metrics.spokenTurnCount}',
              difference: comparison.turnDifference.toDouble(),
              higherIsBetter: true,
            ),

            _buildComparisonCard(
              title: 'Practice Duration',
              icon: Icons.timer_rounded,
              previousValue: _formatDuration(
                previous.metrics.durationSeconds,
              ),
              latestValue: _formatDuration(
                latest.metrics.durationSeconds,
              ),
              difference:
                  comparison.durationDifference.toDouble(),
              higherIsBetter: true,
              differenceLabel: _formatDuration(
                comparison.durationDifference.abs(),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Progress Summary',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 14),

            _buildSummaryTile(
              Icons.emoji_events_rounded,
              service.getScoreSummary(comparison),
            ),

            _buildSummaryTile(
              Icons.record_voice_over_rounded,
              service.getWordSummary(comparison),
            ),

            _buildSummaryTile(
              Icons.chat_rounded,
              service.getTurnSummary(comparison),
            ),

            _buildSummaryTile(
              Icons.timer_rounded,
              service.getDurationSummary(comparison),
            ),

            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'These comparisons reflect your practice activity. '
                'They do not represent a formal measurement of '
                'English proficiency.',
                style: TextStyle(
                  color: Color(0xFF1E40AF),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionHeader(
    String previousScenario,
    String latestScenario,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildSessionLabel(
            'Previous Session',
            previousScenario,
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Icon(
            Icons.compare_arrows_rounded,
            color: _primaryColor,
            size: 28,
          ),
        ),
        Expanded(
          child: _buildSessionLabel(
            'Latest Session',
            latestScenario,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionLabel(
    String title,
    String scenario,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            scenario,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCard({
    required String title,
    required IconData icon,
    required String previousValue,
    required String latestValue,
    required double difference,
    required bool higherIsBetter,
    String? differenceLabel,
  }) {
    final improved = higherIsBetter
        ? difference > 0
        : difference < 0;

    final decreased = higherIsBetter
        ? difference < 0
        : difference > 0;

    final statusColor = improved
        ? Colors.green
        : decreased
            ? Colors.red
            : Colors.blueGrey;

    final status = improved
        ? 'Increased'
        : decreased
            ? 'Decreased'
            : 'No change';

    final change = differenceLabel ??
        difference.abs().toStringAsFixed(
          difference % 1 == 0 ? 0 : 1,
        );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: _secondaryColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildValueColumn('Previous', previousValue),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFF94A3B8),
              ),
              _buildValueColumn('Latest', latestValue),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                improved
                    ? Icons.trending_up
                    : decreased
                        ? Icons.trending_down
                        : Icons.trending_flat,
                color: statusColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$status: $change',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildValueColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryTile(
    IconData icon,
    String summary,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              summary,
              style: const TextStyle(
                color: Color(0xFF334155),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    if (minutes == 0) {
      return '${remainingSeconds}s';
    }

    return '${minutes}m ${remainingSeconds}s';
  }
}
