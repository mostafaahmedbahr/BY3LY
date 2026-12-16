import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/shared_widgets/last_updated_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/legal_content_cubit.dart';
import '../../view_model/legal_content_states.dart';
import 'legal_content_card.dart';
import 'legal_content_shimmer.dart';

/// Body of the About / Terms / Privacy pages: shimmer while loading, error
/// with retry, otherwise the HTML coming from the API.
class LegalContentViewBody extends StatelessWidget {
  const LegalContentViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LegalContentCubit, LegalContentStates>(
      builder: (context, state) {
        final cubit = context.read<LegalContentCubit>();
        final page = cubit.page;

        // A loaded page stays on screen while a refresh runs or fails.
        if (page == null) {
          if (state is LegalContentError) {
            return CustomErrorWidget(
              error: state.error,
              onTap: cubit.getContent,
            );
          }
          if (state is! LegalContentSuccess) {
            return const LegalContentShimmer();
          }
        }

        final updatedAt = page?.updatedAt?.trim();

        // The page title lives in the app bar and the HTML starts with its
        // own heading, so only the body is rendered here.
        return Directionality(
          textDirection: (page?.isRtl ?? true)
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: RefreshIndicator(
            color: context.colors.accent,
            backgroundColor: context.colors.surface,
            onRefresh: cubit.getContent,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                LegalContentCard(html: page?.content ?? ''),
                if (updatedAt != null && updatedAt.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  LastUpdatedLabel(
                    rawUpdatedAt: updatedAt,
                    color: context.colors.textSecondary,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
