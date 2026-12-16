import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/notifications_cubit.dart';
import '../../view_model/notifications_states.dart';

/// All / Read / Unread filter chips with counts from the loaded pages.
class NotificationsReadFilter extends StatelessWidget {
  const NotificationsReadFilter({super.key});

  static String _labelKey(NotificationReadFilter filter) => switch (filter) {
    NotificationReadFilter.all => LocaleKeys.filterAll,
    NotificationReadFilter.read => LocaleKeys.filterRead,
    NotificationReadFilter.unread => LocaleKeys.filterUnread,
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsStates>(
      builder: (context, _) {
        final cubit = context.read<NotificationsCubit>();
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final filter in NotificationReadFilter.values)
              _FilterChip(
                label: context.tr(_labelKey(filter)),
                count: cubit.countFor(filter),
                selected: cubit.readFilter == filter,
                onTap: () => cubit.setReadFilter(filter),
              ),
          ],
        );
      },
    );
  }
}

/// Pill chip: white when inactive, brand-green when active, with a count.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : context.colors.text;
    final countFg = selected ? AppColors.yellowColor : AppColors.mainColor;

    return Material(
      color: selected ? AppColors.mainColor : context.colors.surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? AppColors.mainColor : context.colors.border,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: countFg.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: countFg,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
