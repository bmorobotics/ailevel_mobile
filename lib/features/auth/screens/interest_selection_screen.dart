import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/constants.dart';

class InterestSelectionScreen extends StatefulWidget {
  final String cefrLevel;

  const InterestSelectionScreen({super.key, required this.cefrLevel});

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
                'What do you like to read?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Pick at least 2 topics.',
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
                        if (val) {
                          _selected.add(topic);
                        } else {
                          _selected.remove(topic);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selected.length >= 2
                      ? () => context.go('/login', extra: {
                            'level': widget.cefrLevel,
                            'interests': _selected.toList(),
                          })
                      : null,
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
