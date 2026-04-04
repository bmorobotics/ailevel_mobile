import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/constants.dart';
import '../../../app/theme.dart';

class LevelSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> registrationData;
  const LevelSelectionScreen({super.key, this.registrationData = const {}});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  String? _selected;

  static const Map<String, String> _descriptions = {
    'A1': 'Beginner — basic words only',
    'A2': 'Elementary — simple sentences',
    'B1': 'Intermediate — everyday topics',
    'B2': 'Upper-intermediate — detailed stories',
    'C1': 'Advanced — near-native content',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                "What's your English level?",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'You can change this anytime.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              ...cefrLevels.map(
                (level) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => setState(() => _selected = level),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selected == level
                              ? AppTheme.levelColors[level]!
                              : Theme.of(context).colorScheme.outline,
                          width: _selected == level ? 2 : 1,
                        ),
                        color: _selected == level
                            ? AppTheme.levelColors[level]!.withValues(alpha: 0.1)
                            : null,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.levelColors[level],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              level,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              _descriptions[level]!,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          if (_selected == level)
                            Icon(
                              Icons.check_circle,
                              color: AppTheme.levelColors[level],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selected == null
                      ? null
                      : () => context.go(
                            '/interest-selection',
                            extra: {...widget.registrationData, 'level': _selected},
                          ),
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
