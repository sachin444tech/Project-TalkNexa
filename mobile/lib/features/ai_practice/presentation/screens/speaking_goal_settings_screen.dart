
import 'package:flutter/material.dart';

import 'package:mobile/features/ai_practice/domain/models/speaking_goal_settings.dart';

class SpeakingGoalSettingsScreen extends StatefulWidget {
  final SpeakingGoalSettings initialSettings;

  const SpeakingGoalSettingsScreen({
    super.key,
    this.initialSettings = const SpeakingGoalSettings(),
  });

  @override
  State<SpeakingGoalSettingsScreen> createState() =>
      _SpeakingGoalSettingsScreenState();
}

class _SpeakingGoalSettingsScreenState
    extends State<SpeakingGoalSettingsScreen> {
  late int _dailySessionTarget;
  late int _dailyWordTarget;
  late int _weeklySessionTarget;
  late int _weeklyWordTarget;
  late int _weeklyActiveDayTarget;

  @override
  void initState() {
    super.initState();

    _dailySessionTarget = widget.initialSettings.dailySessionTarget;
    _dailyWordTarget = widget.initialSettings.dailyWordTarget;
    _weeklySessionTarget = widget.initialSettings.weeklySessionTarget;
    _weeklyWordTarget = widget.initialSettings.weeklyWordTarget;
    _weeklyActiveDayTarget =
        widget.initialSettings.weeklyActiveDayTarget;
  }

  void _saveSettings() {
    final settings = SpeakingGoalSettings(
      dailySessionTarget: _dailySessionTarget,
      dailyWordTarget: _dailyWordTarget,
      weeklySessionTarget: _weeklySessionTarget,
      weeklyWordTarget: _weeklyWordTarget,
      weeklyActiveDayTarget: _weeklyActiveDayTarget,
    );

    Navigator.pop(context, settings);
  }

  Widget _buildGoalSlider({
    required String title,
    required String description,
    required int value,
    required int min,
    required int max,
    required int divisions,
    required String unit,
    required ValueChanged<int> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$value $unit',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  'Maximum: $max',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: divisions,
              label: '$value',
              onChanged: (newValue) {
                onChanged(newValue.round());
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speaking Goals'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Customize Your Goals',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Choose realistic targets to build a consistent English '
            'speaking practice habit.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),

          _buildGoalSlider(
            title: 'Daily Speaking Sessions',
            description: 'How many sessions do you want to complete daily?',
            value: _dailySessionTarget,
            min: 1,
            max: 5,
            divisions: 4,
            unit: 'sessions',
            onChanged: (value) {
              setState(() => _dailySessionTarget = value);
            },
          ),

          _buildGoalSlider(
            title: 'Daily Word Target',
            description: 'How many words do you want to speak daily?',
            value: _dailyWordTarget,
            min: 50,
            max: 500,
            divisions: 9,
            unit: 'words',
            onChanged: (value) {
              setState(() => _dailyWordTarget = value);
            },
          ),

          _buildGoalSlider(
            title: 'Weekly Speaking Sessions',
            description: 'How many sessions do you want each week?',
            value: _weeklySessionTarget,
            min: 1,
            max: 20,
            divisions: 19,
            unit: 'sessions',
            onChanged: (value) {
              setState(() => _weeklySessionTarget = value);
            },
          ),

          _buildGoalSlider(
            title: 'Weekly Word Target',
            description: 'How many words do you want to speak weekly?',
            value: _weeklyWordTarget,
            min: 100,
            max: 3000,
            divisions: 29,
            unit: 'words',
            onChanged: (value) {
              setState(() => _weeklyWordTarget = value);
            },
          ),

          _buildGoalSlider(
            title: 'Weekly Active Days',
            description: 'How many different days will you practise?',
            value: _weeklyActiveDayTarget,
            min: 1,
            max: 7,
            divisions: 6,
            unit: 'days',
            onChanged: (value) {
              setState(() => _weeklyActiveDayTarget = value);
            },
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveSettings,
              child: const Text('Save Goals'),
            ),
          ),
        ],
      ),
    );
  }
}
