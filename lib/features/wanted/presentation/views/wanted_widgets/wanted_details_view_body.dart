import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/advertisements/presentation/views/ad_details_widgets/ad_description_card.dart';
import 'package:by3ly/features/advertisements/presentation/views/ad_details_widgets/ad_gallery.dart';
import 'package:by3ly/features/productDetails/presentation/views/product_details_widgets/product_seller_info.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/wanted_model.dart';
import '../../view_model/wanted_details_cubit.dart';
import '../../view_model/wanted_details_states.dart';
import 'wanted_contact_buttons.dart';

/// Photos, title, place, description, then the requester with contact
/// buttons, or a delete button on the user's own request.
class WantedDetailsViewBody extends StatelessWidget {
  const WantedDetailsViewBody({super.key});

  void _onStateChanged(BuildContext context, WantedDetailsStates state) {
    switch (state) {
      case DeleteWantedSuccess(:final message):
        Toast.showSuccessToast(
          context: context,
          msg: (message?.trim().isNotEmpty ?? false)
              ? message!
              : context.tr(LocaleKeys.deleteWanted),
        );
        Navigator.pop(context);
      case DeleteWantedError(:final message):
        Toast.showErrorToast(context: context, msg: message);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WantedDetailsCubit, WantedDetailsStates>(
      listener: _onStateChanged,
      builder: (context, state) {
        final cubit = context.read<WantedDetailsCubit>();
        final wanted = cubit.wanted;
        if (wanted == null) {
          return state is WantedDetailsError
              ? CustomErrorWidget(error: state.message, onTap: cubit.fetch)
              : const CustomLoading();
        }
        final requester = wanted.requester;
        final userId = context.watch<ProfileCubit>().user?.id;
        final isMine = userId != null && requester?.id == userId;
        final description = wanted.description?.trim() ?? '';
        return SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AdGallery(images: wanted.galleryUrls),
              const SizedBox(height: 14),
              _WantedHeader(wanted: wanted),
              const SizedBox(height: 14),
              if (description.isNotEmpty) ...[
                AdDescriptionCard(
                  title: context.tr(LocaleKeys.wantedDescription),
                  description: description,
                ),
                const SizedBox(height: 14),
              ],
              if (isMine)
                _DeleteButton(deleting: state is DeleteWantedLoading)
              else if (requester != null) ...[
                if (requester.id case final id?)
                  ProductSellerInfo(
                    sellerName: requester.name ?? '',
                    sellerId: id,
                    sellerImage: requester.image ?? '',
                  ),
                const SizedBox(height: 14),
                WantedContactButtons(requester: requester),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Title, category, then place and date.
class _WantedHeader extends StatelessWidget {
  const _WantedHeader({required this.wanted});

  final WantedModel wanted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wanted.name ?? '',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: context.colors.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          wanted.categoryLabel,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: context.colors.accent,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: locationRow(context, wanted.location)),
            Text(
              wanted.day,
              style: TextStyle(
                fontSize: 11,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.deleting});

  final bool deleting;

  Future<void> _confirm(BuildContext context) async {
    final title = context.tr(LocaleKeys.deleteWanted);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: title,
      message: context.tr(LocaleKeys.deleteWantedConfirm),
      confirmText: title,
    );
    if (confirmed && context.mounted) {
      context.read<WantedDetailsCubit>().delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: deleting ? null : () => _confirm(context),
      icon: deleting
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.delete_outline_rounded, size: 18),
      label: Text(
        context.tr(LocaleKeys.deleteWanted),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.redColor,
        side: const BorderSide(color: AppColors.redColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }
}
