import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class LevelBadge extends StatelessWidget {
  final String level;
  final bool small;

  const LevelBadge({super.key, required this.level, this.small = false});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.levelColors[level] ?? Colors.grey;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        level,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: small ? 10 : 12,
        ),
      ),
    );
  }
}
