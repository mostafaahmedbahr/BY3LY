import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';

class ConversationsLoadingShimmer extends StatelessWidget {
  const ConversationsLoadingShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, _) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: context.colors.surface,
          border: Border.all(color: context.colors.border),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SimmerLoading(height: 52, width: 52, raduis: 26),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SimmerLoading(height: 13, raduis: 6),
                  SizedBox(height: 8),
                  SimmerLoading(height: 11, raduis: 6),
                  SizedBox(height: 8),
                  SimmerLoading(height: 30, raduis: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConversationsEmpty extends StatelessWidget {
  const ConversationsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 96,
              width: 96,
              decoration: BoxDecoration(
                color: context.colors.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.forum_outlined,
                size: 46,
                color: context.colors.accent,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              context.tr(LocaleKeys.noConversations),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: context.colors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr(LocaleKeys.noConversationsMessage),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
