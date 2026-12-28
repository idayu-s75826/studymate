
import 'package:flutter/material.dart';

class StudyMateLogo extends StatelessWidget {
  final double size;

  const StudyMateLogo({
    super.key,
    this.size = 75,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF9A8CEB),
            Color(0xFF7667D8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7667D8).withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.auto_stories_rounded,
        color: Colors.white,
        size: size * 0.51,
      ),
    );
  }
}
