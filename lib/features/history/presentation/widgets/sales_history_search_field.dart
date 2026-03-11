import 'package:flutter/material.dart';

class SalesHistorySearchField extends StatelessWidget {
  const SalesHistorySearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onClear,
    required this.showClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onClear;
  final bool showClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textInputAction: TextInputAction.search,
        onTapOutside: (_) => focusNode.unfocus(),
        decoration: InputDecoration(
          hintText: 'Поиск по номеру чека или ID',
          prefixIcon: const Icon(Icons.search),
          suffixIcon:
              showClear
                  ? IconButton(
                    onPressed: onClear,
                    icon: const Icon(Icons.close),
                  )
                  : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
