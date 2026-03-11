import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leemon_mobile/app/routing/app_router.dart';
import 'package:leemon_mobile/core/providers/storage/pos_ticket_provider.dart';
import 'package:leemon_mobile/app/theme/theme_colors.dart';

class TopBarMobile extends ConsumerWidget {
  const TopBarMobile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MediaQuery.of(context).padding.top;

    final state = ref.watch(posTicketsProvider);
    final ctrl = ref.read(posTicketsProvider.notifier);

    final tabs = state.tickets;
    final activeId = state.activeTicketId;

    return Container(
      color: ThemeColors.darkGrey,
      height: top + 56,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 18, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      for (int i = 0; i < tabs.length; i++) ...[
                        _TicketTabMobile(
                          text: '${tabs[i].title} · ${tabs[i].itemsCount}',
                          active: tabs[i].id == activeId,
                          showClose: tabs.length > 1,
                          onTap: () => ctrl.selectTicket(tabs[i].id),
                          onClose: () => ctrl.removeTicket(tabs[i].id),
                        ),
                        const SizedBox(width: 6),
                      ],

                      // ✅ Отложка
                      _AddHoldMobile(
                        onTap: () {
                          final newId = ctrl.createTicket(makeActive: true);

                          // ✅ “открывается новая страница кассы”
                          // Если ты уже на кассе — можешь оставить без навигации.
                          context.goNamed(
                            AppRouter.mainName,
                            queryParameters: {'ticket': newId},
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketTabMobile extends StatelessWidget {
  const _TicketTabMobile({
    required this.text,
    required this.active,
    required this.showClose,
    required this.onTap,
    required this.onClose,
  });

  final String text;
  final bool active;
  final bool showClose;
  final VoidCallback onTap;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final bg = active ? const Color(0xFFF3F4F6) : const Color(0xFF536074);
    final fg = active ? Colors.black : Colors.white70;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, style: TextStyle(color: fg, fontSize: 13)),
              if (showClose) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: onClose,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(Icons.close, size: 16, color: fg),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AddHoldMobile extends StatelessWidget {
  const _AddHoldMobile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Icon(Icons.add, size: 18, color: Colors.white70),
                SizedBox(width: 4),
                Text(
                  'Отложка',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
