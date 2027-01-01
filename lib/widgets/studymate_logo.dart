import 'package:flutter/material.dart';

class StudyMateLogo extends StatelessWidget {
  final double size;
  const StudyMateLogo({super.key, this.size = 75});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.075),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFA18AF2), Color(0xFF7656D6), Color(0xFF292342)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.31),
        boxShadow: [
          BoxShadow(color: const Color(0xFF7656D6).withOpacity(0.25),
            blurRadius: size * 0.25, offset: Offset(0, size * 0.10)),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.13),
          borderRadius: BorderRadius.circular(size * 0.25),
          border: Border.all(color: Colors.white.withOpacity(0.22)),
        ),
        child: Icon(Icons.auto_stories_rounded, color: Colors.white, size: size * 0.53),
      ),
    );
  }
}
