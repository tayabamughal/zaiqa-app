import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class MicButton extends StatelessWidget {
  final bool isListening;
  final VoidCallback onTap;

  const MicButton({
    super.key,
    required this.isListening,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isListening ? AppColors.error : AppColors.orange;
    return Semantics(
      button: true,
      label: isListening ? 'Stop listening' : 'Speak',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: isListening ? 0.45 : 0.30),
                blurRadius: isListening ? 14 : 10,
                spreadRadius: isListening ? 2 : 0,
              ),
            ],
          ),
          child: Icon(
            isListening ? Icons.stop_rounded : Icons.mic_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}