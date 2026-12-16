import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_states.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';

/// Shared favourite (heart) button used on every product card in the app.
///
/// - Instant UI: the colour flips at once (optimistic update in [FavCubit])
///   with a small pop animation, and reverts automatically on failure.
/// - Toast is guarded by [productId], so tapping one card never shows
///   duplicate toasts from the other mounted cards.
/// - Only states that concern THIS product trigger a rebuild.
class FavHeartButton extends StatefulWidget {
  const FavHeartButton({
    super.key,
    required this.productId,
    this.initialIsFavourite = false,
    this.size = 30,
    this.iconSize = 18,
    this.withBackground = true,
    this.bordered = false,
    this.favIconColor = AppColors.redColor,
  });

  /// Null-safe: renders nothing when the product has no id.
  final int? productId;

  /// Server value (e.g. `product.isFavourite`) used before any local toggle.
  final bool initialIsFavourite;
  final double size;
  final double iconSize;

  /// Draws the translucent grey bubble behind the heart.
  final bool withBackground;

  /// Draws a surface-coloured circle with a hairline frame that turns red
  /// while the product is a favourite. Takes precedence over
  /// [withBackground].
  final bool bordered;

  /// Colour of the heart when favourited (white when sitting on a red bubble).
  final Color favIconColor;

  @override
  State<FavHeartButton> createState() => _FavHeartButtonState();
}

class _FavHeartButtonState extends State<FavHeartButton> {
  /// Local override so an explicit remove stays un-favourited even when
  /// [FavHeartButton.initialIsFavourite] came as true from the server.
  /// Updated from the cubit listener; the builder that follows reads it.
  bool? _localFav;

  /// True while this button's own request is in flight (for toast guarding).
  bool _waiting = false;

  bool _isFav(FavCubit cubit) {
    // Guests always see a plain (non-favourited) heart.
    if (GuestGuard.isGuest) return false;
    return _localFav ??
        cubit.isFavourite(widget.productId) || widget.initialIsFavourite;
  }

  Future<void> _onTap() async {
    if (widget.productId == null || _waiting) return;
    // Guests must log in before favouriting.
    if (!await GuestGuard.requireLogin(context)) return;
    if (!mounted) return;
    _waiting = true;
    // The cubit emits FavToggleOptimistic right away; the consumer below
    // applies it and repaints this heart.
    context.read<FavCubit>().toggleFavourite(productId: widget.productId!);
  }

  bool _concernsThisProduct(FavStates state) {
    if (state is FavToggleOptimistic) {
      return state.productId == widget.productId;
    }
    if (state is FavToggleSuccess) return state.productId == widget.productId;
    if (state is FavToggleError) return _waiting;
    // A refreshed server list may change any product's status.
    return state is GetFavDataSuccess ||
        state is AddProductToFavSuccess ||
        state is RemoveProductFromFavSuccess;
  }

  void _onStateChanged(BuildContext context, FavStates state) {
    if (state is FavToggleOptimistic) {
      // The toggle may have been started from another screen/card.
      _localFav = state.isNowFavourite;
    } else if (state is FavToggleSuccess) {
      _localFav = state.isNowFavourite;
      if (!_waiting) return;
      _waiting = false;
      final message = state.message?.trim() ?? '';
      Toast.showSuccessToast(
        context: context,
        msg: message.isNotEmpty
            ? message
            : context.tr(
                state.isNowFavourite
                    ? LocaleKeys.addedToFav
                    : LocaleKeys.removedFromFav,
              ),
      );
    } else if (state is FavToggleError) {
      // The cubit already reverted its ids; drop the local override too.
      _waiting = false;
      _localFav = null;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.productId == null) return const SizedBox.shrink();
    return BlocConsumer<FavCubit, FavStates>(
      listenWhen: (_, state) => _concernsThisProduct(state),
      listener: _onStateChanged,
      // The listener has already cleared [_waiting] when an error arrives, so
      // errors always rebuild (they are rare) to repaint the reverted heart.
      buildWhen: (_, state) =>
          state is FavToggleError || _concernsThisProduct(state),
      builder: (context, _) =>
          _buildHeart(context, _isFav(context.read<FavCubit>())),
    );
  }

  Widget _buildHeart(BuildContext context, bool isFav) {
    final icon = AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Icon(
        key: ValueKey(isFav),
        isFav ? Icons.favorite : Icons.favorite_border,
        color: isFav ? widget.favIconColor : context.colors.textSecondary,
        size: widget.iconSize,
      ),
    );

    final Widget button;
    if (widget.bordered || widget.withBackground) {
      button = Container(
        height: widget.size,
        width: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.bordered
              ? context.colors.surface
              : Colors.grey.withValues(alpha: 0.5),
          border: widget.bordered
              ? Border.all(
                  color: isFav ? AppColors.redColor : context.colors.border,
                  width: 1.2,
                )
              : null,
        ),
        child: InkWell(
          onTap: _onTap,
          customBorder: const CircleBorder(),
          child: Center(child: icon),
        ),
      );
    } else {
      button = InkWell(onTap: _onTap, child: icon);
    }

    return Semantics(
      button: true,
      selected: isFav,
      label: context.tr(
        isFav ? LocaleKeys.removerFromFav : LocaleKeys.addToFav,
      ),
      child: button,
    );
  }
}
