
import 'package:flutter/material.dart';

class SpeakingHistorySearchBar extends StatelessWidget {
  final ValueChanged<String> onSearchChanged;

  const SpeakingHistorySearchBar({
    super.key,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onSearchChanged,
      decoration: InputDecoration(
        hintText: 'Search speaking sessions...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: 'Clear search',
          icon: const Icon(Icons.close),
          onPressed: () {
            onSearchChanged('');
          },
        ),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
