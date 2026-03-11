import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class PaymentSheetTopMiniCard extends StatelessWidget {
  const PaymentSheetTopMiniCard({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11.77,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 19.87,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
              height: 1.0,
              letterSpacing: 0,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class PaymentSheetOutlinePillButton extends StatelessWidget {
  const PaymentSheetOutlinePillButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFF3F3F3),
          foregroundColor: const Color(0xFF111827),
          side: const BorderSide(color: Color(0xFF111827), width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: .2,
          ),
        ),
      ),
    );
  }
}

class PaymentSheetKeypad4x4 extends StatelessWidget {
  const PaymentSheetKeypad4x4({
    super.key,
    required this.onDigit,
    required this.onClear,
    required this.onBackspace,
    required this.onDiscount,
    required this.onInvoice,
    required this.onWaybill,
  });

  final void Function(String token) onDigit;
  final VoidCallback? onClear;
  final VoidCallback? onBackspace;
  final VoidCallback? onDiscount;
  final VoidCallback? onInvoice;
  final VoidCallback? onWaybill;

  @override
  Widget build(BuildContext context) {
    const tokens = <String>[
      '7',
      '8',
      '9',
      'C',
      '4',
      '5',
      '6',
      'Скидка',
      '1',
      '2',
      '3',
      'Счет на\nоплату',
      '⌫',
      '0',
      '.',
      'Наклад',
    ];

    Widget cell(String v) {
      final isClear = v == 'C';
      final isBack = v == '⌫';
      final isAction =
          v.contains('Скидка') || v.contains('Счет') || v.contains('Наклад');

      if (isBack) {
        return PaymentSheetKeyButton(
          onTap: onBackspace,
          child: const PaymentSheetBackspaceIcon(),
        );
      }

      if (isClear) {
        return PaymentSheetKeyButton(
          onTap: onClear,
          child: const Text(
            'C',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFFE53935),
            ),
          ),
        );
      }

      if (isAction) {
        VoidCallback? cb;
        if (v.startsWith('Скидка')) cb = onDiscount;
        if (v.startsWith('Счет')) cb = onInvoice;
        if (v.startsWith('Наклад')) cb = onWaybill;

        return PaymentSheetKeyButton(
          onTap: cb,
          child: Text(
            v,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
              height: 1.15,
            ),
          ),
        );
      }

      return PaymentSheetKeyButton(
        onTap: () => onDigit(v),
        child: Text(
          v,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
      );
    }

    return GridView.builder(
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tokens.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemBuilder: (_, i) {
        return cell(tokens[i]);
      },
    );
  }
}

class PaymentSheetKeyButton extends StatelessWidget {
  const PaymentSheetKeyButton({
    super.key,
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF2F2F2),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(child: child),
      ),
    );
  }
}

class PaymentSheetBottomWideButton extends StatelessWidget {
  const PaymentSheetBottomWideButton({
    super.key,
    required this.text,
    required this.bg,
    required this.fg,
    required this.onTap,
    required this.height,
    required this.fs,
    this.loading = false,
    this.leading,
  });

  final String text;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;
  final bool loading;
  final double height;
  final Widget? leading;
  final double fs;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child:
            loading
                ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: 8),
                    ],
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: fs,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .4,
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}

class PaymentSheetBackspaceIcon extends StatelessWidget {
  const PaymentSheetBackspaceIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SvgPicture.asset('assets/svg/exclude.svg', width: 27, height: 18),
    );
  }
}

class PaymentSheetCardIcon extends StatelessWidget {
  const PaymentSheetCardIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 16,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Container(width: 10, height: 3, color: Colors.white),
      ),
    );
  }
}
