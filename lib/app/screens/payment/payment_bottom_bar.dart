import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PaymentBottomBar extends StatelessWidget {
  const PaymentBottomBar({
    super.key,
    required this.leftAmountText,
    required this.totalText,
    required this.onLeftAction,
    required this.onPay,
    this.leftIconSvg = 'assets/svg/card.svg',
    this.payText = 'ОПЛАТА',
  });

  final String leftAmountText;
  final String totalText;

  final VoidCallback onLeftAction;
  final VoidCallback onPay;

  final String leftIconSvg;
  final String payText;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                blurRadius: 14,
                offset: const Offset(0, 6),
                color: Colors.black.withOpacity(0.08),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _AmountsRow(
                leftAmountText: leftAmountText,
                totalText: totalText,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  PaymentLeftActionButton(
                    onTap: onLeftAction,
                    iconSvg: leftIconSvg,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PaymentPayButton(
                      onTap: onPay,
                      text: payText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Верхняя строка с суммами
class _AmountsRow extends StatelessWidget {
  const _AmountsRow({
    required this.leftAmountText,
    required this.totalText,
  });

  final String leftAmountText;
  final String totalText;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              leftAmountText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF8D8D8D),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            totalText,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

/// Левая маленькая кнопка (жёлтая) с SVG иконкой
class PaymentLeftActionButton extends StatelessWidget {
  const PaymentLeftActionButton({
    super.key,
    required this.onTap,
    required this.iconSvg,
    this.width = 74,
    this.height = 54,
    this.backgroundColor = const Color(0xFFFFB300),
    this.radius = 10,
    this.iconSize = 22,
    this.iconColor = Colors.white,
  });

  final VoidCallback onTap;
  final String iconSvg;

  final double width;
  final double height;
  final Color backgroundColor;
  final double radius;
  final double iconSize;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Center(
            child: SvgPicture.asset(
              iconSvg,
              width: iconSize,
              height: iconSize,
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            ),
          ),
        ),
      ),
    );
  }
}

/// Правая большая кнопка (зелёная) с текстом "ОПЛАТА"
class PaymentPayButton extends StatelessWidget {
  const PaymentPayButton({
    super.key,
    required this.onTap,
    required this.text,
    this.height = 54,
    this.backgroundColor = const Color(0xFF35C48A),
    this.radius = 10,
    this.textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.3,
    ),
  });

  final VoidCallback onTap;
  final String text;

  final double height;
  final Color backgroundColor;
  final double radius;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Center(
            child: Text(text, style: textStyle),
          ),
        ),
      ),
    );
  }
}
