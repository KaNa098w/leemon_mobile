import 'package:flutter/material.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';

class HistorySaleCard extends StatelessWidget {
  const HistorySaleCard({
    super.key,
    required this.saleNumber,
    required this.saleDate,
    required this.saleAmount,
    required this.isReturned,
    required this.expanded,
    required this.selectedCount,
    required this.selectedTotal,
    required this.refundLoading,
    required this.onToggleExpand,
    required this.onSubmitRefund,
    required this.items,
  });

  final String saleNumber;
  final String saleDate;
  final String saleAmount;
  final bool isReturned;
  final bool expanded;
  final int selectedCount;
  final String selectedTotal;
  final bool refundLoading;
  final VoidCallback onToggleExpand;
  final VoidCallback onSubmitRefund;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ThemeColors.grey9),
        ),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onToggleExpand,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Чек № $saleNumber',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ThemeColors.darkGrey,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isReturned
                                    ? const Color(0xFFFFE6D6)
                                    : const Color(0xFFE8F6E3),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isReturned ? 'Возврат' : 'Закрыт',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color:
                                  isReturned
                                      ? const Color(0xFFB54708)
                                      : const Color(0xFF258808),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          turns: expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 180),
                          child: const Icon(
                            Icons.expand_more,
                            color: ThemeColors.darkGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          saleDate,
                          style: const TextStyle(
                            fontSize: 12,
                            color: ThemeColors.grey6,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Итого: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: ThemeColors.grey6,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          saleAmount,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: ThemeColors.darkGrey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (expanded) ...[
              const Divider(height: 1, color: ThemeColors.grey7),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                child: Column(
                  children: [
                    ...items,
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('В чеке нет позиций'),
                      ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ThemeColors.iBrandPrimary.withValues(
                            alpha: 0.22,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.playlist_add_check_circle_outlined,
                            size: 18,
                            color: ThemeColors.iBrandPrimary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Выбрано: $selectedCount • $selectedTotal',
                              style: const TextStyle(
                                fontSize: 13,
                                color: ThemeColors.darkGrey,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed:
                            (selectedCount == 0 || refundLoading)
                                ? null
                                : onSubmitRefund,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ThemeColors.iBrandPrimary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: ThemeColors.grey3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon:
                            refundLoading
                                ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : const Icon(Icons.assignment_return_outlined),
                        label: Text(
                          selectedCount == 0
                              ? 'Выберите товары'
                              : 'Подтвердить возврат',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
