import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../shared/constants.dart';

class LevelSwitcher extends StatelessWidget {
  final String currentLevel;
  final List<String> availableLevels;
  final ValueChanged<String> onLevelChanged;

  const LevelSwitcher({
    super.key,
    required this.currentLevel,
    required this.availableLevels,
    required this.onLevelChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: cefrLevels.map((level) {
          final isAvailable = availableLevels.contains(level);
          final isSelected = level == currentLevel;
          final color = AppTheme.levelColors[level]!;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: isAvailable ? () => onLevelChanged(level) : null,
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isAvailable ? color : color.withValues(alpha: 0.3),
                  ),
                ),
                child: isAvailable
                    ? Text(
                        level,
                        style: TextStyle(
                          color: isSelected ? Colors.white : color,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            level,
                            style: TextStyle(
                              color: color.withValues(alpha: 0.4),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: 10,
                            height: 10,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: color.withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
