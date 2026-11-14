import 'package:flutter/material.dart';

import 'package:mobile/features/ai_practice/domain/models/speaking_history_sort.dart';

class SpeakingHistorySortMenu extends StatelessWidget {
  final SpeakingHistorySort selectedSort;
  final ValueChanged<SpeakingHistorySort> onSortChanged;

  const SpeakingHistorySortMenu({
    super.key,
    required this.selectedSort,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<SpeakingHistorySort>(
      initialValue: selectedSort,
      decoration: const InputDecoration(
        labelText: 'Sort by',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      items: SpeakingHistorySort.values.map((sort) {
        return DropdownMenuItem<SpeakingHistorySort>(
          value: sort,
          child: Text(sort.label),
        );
      }).toList(),
      onChanged: (sort) {
        if (sort != null) {
          onSortChanged(sort);
        }
      },
    );
  }
}
