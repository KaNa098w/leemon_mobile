import 'package:flutter/material.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';
import 'package:leemon_mobile/core/models/sale_model.dart';
import 'package:leemon_mobile/features/history/presentation/models/refund_pick.dart';

class HistorySaleItemRow extends StatelessWidget {
  const HistorySaleItemRow({
    super.key,
    required this.item,
    required this.pick,
    required this.maxQty,
    required this.refundedQty,
    required this.money,
    required this.onToggle,
    required this.onChangeQty,
  });

  final SaleItemModel item;
  final RefundPick? pick;
  final int maxQty;
  final int refundedQty;
  final String Function(num value) money;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onChangeQty;

  @override
  Widget build(BuildContext context) {
    final checked = pick?.checked ?? false;
    final qty = (pick?.quantity ?? 0).clamp(0, maxQty);
    final unit =
        (item.product?.measurementUnit.trim().isNotEmpty ?? false)
            ? item.product!.measurementUnit
            : 'шт.';
    final name = item.product?.name ?? 'Без названия';
    final disabled = maxQty <= 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: checked ? const Color(0xFFF7F9FF) : const Color(0xFFF6F7F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              checked
                  ? ThemeColors.iBrandPrimary.withValues(alpha: 0.3)
                  : ThemeColors.grey7,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                value: checked,
                onChanged: disabled ? null : (v) => onToggle(v ?? false),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color:
                            disabled ? ThemeColors.grey6 : ThemeColors.darkGrey,
                      ),
                    ),
                    if (refundedQty > 0) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Уже возвращено: $refundedQty из ${item.quantity}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: ThemeColors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                money(item.price),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: ThemeColors.darkGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (disabled)
            const Text(
              'Недоступно для возврата',
              style: TextStyle(
                fontSize: 12,
                color: ThemeColors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            Row(
              children: [
                _QtyButton(
                  icon: Icons.remove,
                  enabled: qty > 0,
                  onTap: () => onChangeQty(qty - 1),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color:
                        checked
                            ? ThemeColors.iBrandPrimary.withValues(alpha: 0.12)
                            : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: ThemeColors.grey4),
                  ),
                  child: Text(
                    '$qty / $maxQty',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color:
                          checked
                              ? ThemeColors.iBrandPrimary
                              : ThemeColors.darkGrey,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _QtyButton(
                  icon: Icons.add,
                  enabled: qty < maxQty,
                  onTap: () => onChangeQty(qty + 1),
                ),
                const Spacer(),
                Text(
                  '${money(item.price * qty)} $unit',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: ThemeColors.darkGrey,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: enabled ? onTap : null,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: enabled ? Colors.white : ThemeColors.grey7,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ThemeColors.grey4),
          ),
          child: Icon(
            icon,
            size: 16,
            color: enabled ? ThemeColors.darkGrey : ThemeColors.grey6,
          ),
        ),
      ),
    );
  }
}
