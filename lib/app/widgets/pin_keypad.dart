import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:leemon_mobile/core/theme_colors.dart';

typedef PinChanged = void Function(String pin);

class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.pin,
    required this.onChanged,
    this.length = 4,
    this.onCompleted,
    this.haptic = true,
  });

  final String pin;
  final int length;
  final PinChanged onChanged;
  final VoidCallback? onCompleted;
  final bool haptic;

  void _tapDigit(BuildContext context, String d) {
    if (pin.length >= length) return;

    if (haptic) HapticFeedback.lightImpact();

    final next = pin + d;
    onChanged(next);

    if (next.length == length) onCompleted?.call();
  }

  void _backspace() {
    if (pin.isEmpty) return;
    if (haptic) HapticFeedback.selectionClick();
    onChanged(pin.substring(0, pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final keys = <_KeySpec>[
      const _KeySpec.digit('1'),
      const _KeySpec.digit('2'),
      const _KeySpec.digit('3'),
      const _KeySpec.digit('4'),
      const _KeySpec.digit('5'),
      const _KeySpec.digit('6'),
      const _KeySpec.digit('7'),
      const _KeySpec.digit('8'),
      const _KeySpec.digit('9'),
      const _KeySpec.digit('.'),
      // const _KeySpec.empty(),
      const _KeySpec.digit('0'),
      const _KeySpec.backspace(),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth * 0.86).clamp(260.0, 520.0);
        final spacing = 18.0;
        final size = ((w - spacing * 2) / 3).clamp(64.0, 92.0);

        return Column(
          children: [
            _PinDots(pinLength: pin.length, total: length),
            const SizedBox(height: 16),
            Wrap(
              spacing: spacing,
              runSpacing: spacing,
              alignment: WrapAlignment.center,
              children:
                  keys.map((k) {
                    if (k.kind == _KeyKind.empty) {
                      return SizedBox(width: size, height: size);
                    }

                    if (k.kind == _KeyKind.backspace) {
                      return _KeyButton(
                        size: size,
                        onTap: _backspace,
                        child: const Icon(Icons.backspace_outlined, size: 22),
                      );
                    }

                    // digit
                    return _KeyButton(
                      size: size,
                      onTap: () => _tapDigit(context, k.value!),
                      child: Text(
                        k.value!,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: ThemeColors.darkGrey,
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ],
        );
      },
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.size,
    required this.child,
    required this.onTap,
  });

  final double size;
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.grey.shade50,
      borderRadius: BorderRadius.circular(18),
      elevation: 2, // ✅ маленькая тень
      shadowColor: Colors.black.withOpacity(0.5), // ✅ мягче
      child: InkWell(
        borderRadius: BorderRadius.circular(18),

        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _PinDots extends StatelessWidget {
  const _PinDots({required this.pinLength, required this.total});

  final int pinLength;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final filled = i < pinLength;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 14,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? ThemeColors.darkGrey : Colors.grey.shade300,
          ),
        );
      }),
    );
  }
}

enum _KeyKind { digit, backspace, empty }

class _KeySpec {
  const _KeySpec._(this.kind, this.value);

  final _KeyKind kind;
  final String? value;

  const _KeySpec.digit(String v) : this._(_KeyKind.digit, v);
  const _KeySpec.backspace() : this._(_KeyKind.backspace, null);
  const _KeySpec.empty() : this._(_KeyKind.empty, null);
}
