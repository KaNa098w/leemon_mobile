import 'package:flutter/material.dart';
import 'package:leemon_mobile/features/home/presentation/widgets/step_btn.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';

class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.count,
    required this.onAdd,
    required this.onSub,
  });

  final int count;
  final VoidCallback onAdd;
  final VoidCallback onSub;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: ThemeColors.grey10,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StepBtn(icon: Icons.remove, onTap: onSub),
          SizedBox(
            width: 40,
            child: Center(
              child: Text(
                '$count',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          StepBtn(icon: Icons.add, onTap: onAdd),
        ],
      ),
    );
  }
}
