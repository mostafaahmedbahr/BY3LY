import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/my_ads_data_model.dart';
import '../../view_model/advertisements_cubit.dart';
import '../../view_model/advertisements_states.dart';
import 'ad_actions.dart';
import 'ad_palette.dart';

/// Rebuilds [builder] only when a state about [adId] arrives.
class _AdActionBuilder extends StatelessWidget {
  const _AdActionBuilder({required this.adId, required this.builder});

  final int? adId;
  final Widget Function(BuildContext context, AdvertisementsCubit cubit)
  builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdvertisementsCubit, AdvertisementsStates>(
      buildWhen: (_, state) => state is AdActionState && state.adId == adId,
      builder: (context, _) =>
          builder(context, context.read<AdvertisementsCubit>()),
    );
  }
}

/// Outlined button used by every secondary ad action.
class _AdOutlinedButton extends StatelessWidget {
  const _AdOutlinedButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.mainColor,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const _ButtonSpinner()
          : Icon(icon, size: 18, color: color),
      label: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }
}

class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner({this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }
}

/// Red delete button with a spinner while the request is in flight.
class AdDeleteButton extends StatelessWidget {
  const AdDeleteButton({super.key, required this.ad});

  final Ads ad;

  @override
  Widget build(BuildContext context) {
    return _AdActionBuilder(
      adId: ad.id,
      builder: (context, cubit) {
        final deleting = cubit.isDeleting(ad.id);
        return ElevatedButton.icon(
          onPressed: deleting
              ? null
              : () => AdActions.confirmDelete(context, ad),
          icon: deleting
              ? const _ButtonSpinner(color: Colors.white)
              : const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: Colors.white,
                ),
          label: Text(
            context.tr(LocaleKeys.deleteAd),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.redColor,
            disabledBackgroundColor: AppColors.redColor.withValues(alpha: 0.6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 11),
            elevation: 0,
          ),
        );
      },
    );
  }
}

/// Opens the options sheet; disabled while the ad has a request in flight.
class AdOptionsButton extends StatelessWidget {
  const AdOptionsButton({super.key, required this.ad, required this.onTap});

  final Ads ad;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _AdActionBuilder(
      adId: ad.id,
      builder: (context, cubit) => _AdOutlinedButton(
        icon: Icons.settings_outlined,
        label: context.tr(LocaleKeys.optionsLabel),
        onPressed: cubit.isBusy(ad.id) ? null : onTap,
      ),
    );
  }
}

/// Opens the edit page and calls [onSaved] when the ad was updated.
class AdEditButton extends StatelessWidget {
  const AdEditButton({super.key, required this.ad, required this.onSaved});

  final Ads ad;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    return _AdOutlinedButton(
      icon: Icons.edit_outlined,
      label: context.tr(LocaleKeys.editAd),
      onPressed: () async {
        if (await AdActions.edit(context, ad) && context.mounted) onSaved();
      },
    );
  }
}

/// Pauses an active ad, or resumes / republishes a hidden one. Calls
/// [onChanged] when the ad was edited or republished on the way.
class AdPauseToggleButton extends StatelessWidget {
  const AdPauseToggleButton({
    super.key,
    required this.ad,
    required this.onChanged,
  });

  final Ads ad;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return _AdActionBuilder(
      adId: ad.id,
      builder: (context, cubit) => _AdOutlinedButton(
        icon: AdPalette.toggleIcon(ad.isActive),
        label: context.tr(AdActions.toggleLabelKey(ad)),
        color: AdPalette.toggleColor(ad.isActive),
        loading: cubit.isTogglingPause(ad.id),
        onPressed: () async {
          if (await AdActions.confirmTogglePause(context, ad) &&
              context.mounted) {
            onChanged();
          }
        },
      ),
    );
  }
}
