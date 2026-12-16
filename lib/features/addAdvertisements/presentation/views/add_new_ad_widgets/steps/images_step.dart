import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/image_source_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../view_model/add_new_ad_cubit.dart';
import '../images_picker.dart';

class ImagesStep extends StatelessWidget {
  const ImagesStep({super.key});

  Future<void> _addImages(BuildContext context) async {
    final cubit = context.read<AddNewAdCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final limitMessage = context.tr(
      LocaleKeys.maxImagesReached,
      args: ['${AddNewAdCubit.maxImages}'],
    );
    final source = await showImageSourceSheet(context);
    if (source == null) return;
    final limitReached = await cubit.addImages(source);
    if (limitReached) {
      messenger.showSnackBar(SnackBar(content: Text(limitMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ImagesPicker(onAdd: () => _addImages(context)),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: context.colors.textSecondary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                context.tr(LocaleKeys.imagesHint),
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.4,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
