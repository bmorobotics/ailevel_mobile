import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class VocabularyOverlay extends StatelessWidget {
  final String word;
  final String cefrLevel;
  final String definition;
  final String? exampleSentence;
  final String? turkishMeaning;
  final VoidCallback onSave;
  final VoidCallback onClose;

  const VocabularyOverlay({
    super.key,
    required this.word,
    required this.cefrLevel,
    required this.definition,
    this.exampleSentence,
    this.turkishMeaning,
    required this.onSave,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final levelColor = AppTheme.levelColors[cefrLevel] ?? Colors.grey;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  word,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: levelColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  cefrLevel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: onClose,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(definition, style: Theme.of(context).textTheme.bodyLarge),
          if (exampleSentence != null) ...[
            const SizedBox(height: 8),
            Text(
              '"$exampleSentence"',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
          if (turkishMeaning != null) ...[
            const SizedBox(height: 8),
            Text(
              'TR: $turkishMeaning',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.bookmark_add_outlined, size: 18),
              label: const Text('Save Word'),
            ),
          ),
        ],
      ),
    );
  }
}
