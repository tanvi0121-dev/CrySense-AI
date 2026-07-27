import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class FeatureChip extends StatelessWidget {
  final String text;

  const FeatureChip({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: AppColors.textDark),
      ),
    );
  }
}
