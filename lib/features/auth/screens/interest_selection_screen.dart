import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/constants.dart';

class InterestSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> registrationData;

  const InterestSelectionScreen({super.key, required this.registrationData});

  @override
  State<InterestSelectionScreen> createState() => _InterestSelectionScreenState();
}

class _InterestSelectionScreenState extends State<InterestSelectionScreen> {
  final Set<String> _selected = {};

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
                'Ne okumayı seversin?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'En az 1 konu seç.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: topicList.map((topic) {
                  final isSelected = _selected.contains(topic);
                  return FilterChip(
                    label: Text(topicLabels[topic]!),
                    selected: isSelected,
                    onSelected: (val) {
                      setState(() {
                        if (val) _selected.add(topic);
                        else _selected.remove(topic);
                      });
                    },
                  );
                }).toList(),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selected.isNotEmpty
                      ? () => context.go('/reading-goal', extra: {
                            ...widget.registrationData,
                            'interests': _selected.toList(),
                          })
                      : null,
                  child: const Text('Devam Et'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
