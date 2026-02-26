import 'package:flutter/material.dart';
import 'package:leemon_mobile/core/theme_colors.dart';

class FakeSearchField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: ThemeColors.grey10,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerLeft,
      child: const Text(
        'Поиск товаров',
        style: TextStyle(fontSize: 14, color: Colors.grey),
      ),
    );
  }
}
