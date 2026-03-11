import 'package:flutter/material.dart';

class StepBtn extends StatelessWidget {
  const StepBtn({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(width: 36, height: 34, child: Icon(icon, size: 18)),
      ),
    );
  }
}
