import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/report_form_cubit.dart';
import '../../view_model/report_form_states.dart';
import '../../view_model/report_product_cubit.dart';
import '../../view_model/report_product_states.dart';
import 'report_reason_tile.dart';
import 'report_reasons_empty.dart';
import 'report_reasons_shimmer.dart';

/// Picks loading / error / empty / list for the reasons of this flow.
class ReportReasonsSection extends StatelessWidget {
  const ReportReasonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.read<ReportFormCubit>().flow;
    return BlocBuilder<ReportProductCubit, ReportProductStates>(
      builder: (context, state) {
        final cubit = context.read<ReportProductCubit>();
        final reasons = cubit.reasonsFor(flow);

        if (reasons.isEmpty && cubit.isLoading(flow)) {
          return const ReportReasonsShimmer();
        }
        if (reasons.isEmpty &&
            state is ReportReasonsErrorState &&
            state.flow == flow) {
          return CustomErrorWidget(
            error: state.error,
            onTap: () => cubit.getReasons(flow),
          );
        }
        if (reasons.isEmpty) return const ReportReasonsEmpty();

        // Only the selection rebuilds when a reason is tapped.
        return BlocBuilder<ReportFormCubit, ReportFormStates>(
          builder: (context, _) {
            final form = context.read<ReportFormCubit>();
            return Column(
              children: [
                for (final reason in reasons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReportReasonTile(
                      label: reason.label,
                      selected: form.selectedReasonId == reason.id,
                      onTap: () => form.selectReason(reason.id),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
