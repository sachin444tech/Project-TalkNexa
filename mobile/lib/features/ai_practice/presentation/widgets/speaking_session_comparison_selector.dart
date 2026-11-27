
import 'package:flutter/material.dart';

import 'package:mobile/features/ai_practice/domain/models/speaking_session_result.dart';

class SpeakingSessionComparisonSelector extends StatelessWidget {
  final List<SpeakingSessionResult> sessions;
  final String? selectedPreviousId;
  final String? selectedLatestId;
  final ValueChanged<String?> onPreviousChanged;
  final ValueChanged<String?> onLatestChanged;
  final VoidCallback onCompare;

  const SpeakingSessionComparisonSelector({
    super.key,
    required this.sessions,
    required this.selectedPreviousId,
    required this.selectedLatestId,
    required this.onPreviousChanged,
    required this.onLatestChanged,
    required this.onCompare,
  });

  @override
  Widget build(BuildContext context) {
    final canCompare = selectedPreviousId != null &&
        selectedLatestId != null &&
        selectedPreviousId != selectedLatestId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose Sessions to Compare',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),

        _buildDropdown(
          label: 'Previous Session',
          selectedId: selectedPreviousId,
          onChanged: onPreviousChanged,
        ),

        const SizedBox(height: 16),

        _buildDropdown(
          label: 'Latest Session',
          selectedId: selectedLatestId,
          onChanged: onLatestChanged,
        ),

        const SizedBox(height: 22),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: canCompare ? onCompare : null,
            icon: const Icon(Icons.compare_arrows_rounded),
            label: const Text('Compare Sessions'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? selectedId,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: selectedId,
          isExpanded: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          hint: const Text('Select a speaking session'),
          items: sessions.map((session) {
            final date =
                '${session.completedAt.day.toString().padLeft(2, '0')}/'
                '${session.completedAt.month.toString().padLeft(2, '0')}/'
                '${session.completedAt.year}';

            return DropdownMenuItem<String>(
              value: session.id,
              child: Text(
                '${session.scenario} • $date',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
