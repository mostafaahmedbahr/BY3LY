import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/how_to_make_purchase_cubit.dart';
import '../../view_model/how_to_make_purchase_states.dart';
import 'how_to_make_purchase_shimmer.dart';
import 'purchase_footer.dart';
import 'purchase_instructions_card.dart';

class HowToMakePurchaseViewBody extends StatelessWidget {
  const HowToMakePurchaseViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HowToMakePurchaseCubit, HowToMakePurchaseStates>(
      builder: (context, state) {
        final cubit = context.read<HowToMakePurchaseCubit>();
        final instructions = cubit.instructions;

        // Loaded instructions stay on screen while a reload runs or fails.
        if (instructions == null) {
          if (state is HowToMakePurchaseError) {
            return CustomErrorWidget(
              error: state.error,
              onTap: cubit.getInstructions,
            );
          }
          if (state is! HowToMakePurchaseSuccess) {
            return const HowToMakePurchaseShimmer();
          }
        }

        return Directionality(
          textDirection: (instructions?.isRtl ?? true)
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              if (instructions != null)
                PurchaseInstructionsCard(instructions: instructions),
              PurchaseFooter(updatedAt: instructions?.updatedAt),
            ],
          ),
        );
      },
    );
  }
}
