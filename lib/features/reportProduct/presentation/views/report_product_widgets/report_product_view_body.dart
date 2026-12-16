import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/report_form_cubit.dart';
import '../../view_model/report_product_cubit.dart';
import 'report_form_listener.dart';
import 'report_header.dart';
import 'report_notes_field.dart';
import 'report_reasons_section.dart';
import 'report_send_button.dart';

/// Header, reasons, notes and the send button of either report flow.
class ReportProductViewBody extends StatelessWidget {
  const ReportProductViewBody({super.key, this.sellerId, this.productId});

  final int? sellerId;
  final int? productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (context) {
        final reasons = context.read<ReportProductCubit>();
        final form = ReportFormCubit(
          reasons.reportProductsRepos,
          sellerId: sellerId,
          productId: productId,
        );
        // Loaded on demand the first time the screen opens; the reasons are
        // kept in the app-wide ReportProductCubit, so reopening does not
        // refetch.
        reasons.loadIfNeeded(form.flow);
        return form;
      },
      child: ReportFormListener(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            ReportHeader(),
            CustomSizedBox(height: 16),
            ReportReasonsSection(),
            CustomSizedBox(height: 8),
            ReportNotesField(),
            CustomSizedBox(height: 28),
            ReportSendButton(),
          ],
        ),
      ),
    );
  }
}
