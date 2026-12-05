import 'package:by3ly/core/shared_widgets/fav_heart_button.dart';
import 'package:by3ly/core/shared_widgets/product_badges.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_states.dart';
import '../../main_importants.dart';

// ---------------------------------------------------------------------------
// Modern unified product identity used in EVERY place products appear.
//
// Clean white cards, hairline borders, image-forward layout, dark bold
// prices, minimal heart buttons. No heavy shadows, no coloured pills.
// ---------------------------------------------------------------------------

List<BoxShadow> get _cardShadow => [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.04),
    blurRadius: 10,
    offset: const Offset(0, 4),
  ),
];

BorderSide get _cardBorder => BorderSide(color: AppColors.border, width: 1);

/// Minimal heart: white circle, hairline frame (always), grey outline
/// heart that flips to a solid red heart instantly on toggle.
///
/// Public so non-list surfaces (e.g. the compare screen) can show the exact
/// same heart used on every product card.
class MinimalHeart extends StatefulWidget {
  const MinimalHeart({
    super.key,
    required this.productId,
    required this.initialIsFavourite,
    this.size = 32,
    this.iconSize = 18,
  });

  final int? productId;
  final bool initialIsFavourite;
  final double size;
  final double iconSize;

  @override
  State<MinimalHeart> createState() => _MinimalHeartState();
}

class _MinimalHeartState extends State<MinimalHeart> {
  bool? _localFav;

  void _setLocalFav(bool? value) {
    if (_localFav == value || !mounted) return;
    setState(() => _localFav = value);
  }

  @override
  Widget build(BuildContext context) {
    // read (not watch): the listener below only reacts to this product.
    final cubit = context.read<FavCubit>();
    final isFav = GuestGuard.isGuest
        ? false
        : (_localFav ??
              cubit.isFavourite(widget.productId) || widget.initialIsFavourite);

    return BlocListener<FavCubit, FavStates>(
      listener: (context, state) {
        if (state is GetFavDataSuccess ||
            state is AddProductToFavSuccess ||
            state is RemoveProductFromFavSuccess) {
          // Server list refreshed — re-read the ids for this product.
          if (mounted) setState(() {});
          return;
        }
        if (state is FavToggleOptimistic &&
            state.productId == widget.productId) {
          _setLocalFav(state.isNowFavourite);
        } else if (state is FavToggleSuccess &&
            state.productId == widget.productId) {
          _setLocalFav(state.isNowFavourite);
        } else if (state is FavToggleError) {
          _setLocalFav(null);
        }
      },
      child: Container(
        height: widget.size,
        width: widget.size,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: isFav ? AppColors.redColor : AppColors.border,
            width: 1.2,
          ),
        ),
        child: Center(
          child: FavHeartButton(
            productId: widget.productId,
            initialIsFavourite: widget.initialIsFavourite,
            withBackground: false,
            iconSize: widget.iconSize,
          ),
        ),
      ),
    );
  }
}

/// Location row is hidden completely when there is no location.
Widget locationRow(String? location) {
  if (location?.trim().isNotEmpty != true) {
    return const SizedBox.shrink();
  }
  return Row(
    children: [
      SvgPicture.asset(AppImages.location, width: 13, height: 13),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          location!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ),
    ],
  );
}

Widget ratingChip(String rating) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star_rounded, size: 14, color: AppColors.yellowColor),
      const SizedBox(width: 2),
      Text(
        rating,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
    ],
  );
}

bool _hasValue(String? v) => v?.trim().isNotEmpty ?? false;

/// Shared horizontal product card used everywhere products are listed
/// in rows (search, favourites, seller products...).
class ProductRowCard extends StatelessWidget {
  const ProductRowCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.location,
    this.type,
    this.model,
    this.price,
    this.date,
    this.rating,
    this.productId,
    this.initialIsFavourite = false,
    this.isUrgent = false,
    this.featured = false,
    this.views,
    this.bottomWidget,
    required this.onTap,
  });

  final String imageUrl;
  final String title;
  final String? location;
  final String? type;
  final String? model;
  final String? price;
  final String? date;
  final String? rating;
  final int? productId;
  final bool initialIsFavourite;

  /// Ads flagged `is_urgent` get the red urgent pill.
  final bool isUrgent;

  /// Ads with `status == 3` get the yellow "featured" pill.
  final bool featured;

  /// Total views, shown next to the date when the API provides it.
  final int? views;

  /// Optional extra row at the bottom (e.g. remove-from-fav action).
  final Widget? bottomWidget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.fromBorderSide(_cardBorder),
          boxShadow: _cardShadow,
        ),
        // The image fills the card's full height (min 96) instead of
        // leaving a gap under it when the details are taller. The details
        // decide the height; the image is pinned beside them.
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 92 + 10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (isUrgent || featured) ...[
                      ProductBadges(
                        isUrgent: isUrgent,
                        featured: featured,
                        elevated: false,
                      ),
                      const SizedBox(height: 3),
                    ],
                    locationRow(location),
                    // Type/model line only takes space when it has text.
                    if (_hasValue(type) || _hasValue(model)) ...[
                      const SizedBox(height: 2),
                      Text(
                        [type, model]
                            .where((e) => (e?.trim().isNotEmpty ?? false))
                            .join('  •  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            price ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        if (_hasValue(rating) && rating != '-')
                          ratingChip(rating!),
                        if (productId != null) ...[
                          const SizedBox(width: 8),
                          MinimalHeart(
                            productId: productId,
                            initialIsFavourite: initialIsFavourite,
                            size: 30,
                            iconSize: 17,
                          ),
                        ],
                      ],
                    ),
                    if (_hasValue(date) || (views ?? 0) > 0) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (_hasValue(date))
                            Expanded(
                              child: Text(
                                date!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          if ((views ?? 0) > 0) ProductViewsLabel(views: views),
                        ],
                      ),
                    ],
                    if (bottomWidget != null) ...[
                      const SizedBox(height: 4),
                      bottomWidget!,
                    ],
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 92,
              child: CustomNetWorkImage(
                imageUrl: imageUrl,
                raduis: 12,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared vertical product card used everywhere products are shown
/// in grids / horizontal lists (home best-view, sub-category, see-all,
/// related...). Image bleeds to the card edges, heart floats on top.
class ProductGridCard extends StatelessWidget {
  const ProductGridCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.location,
    this.type,
    this.model,
    this.price,
    this.date,
    this.rating,
    this.productId,
    this.initialIsFavourite = false,
    this.isUrgent = false,
    this.featured = false,
    this.views,
    this.imageHeight = 120,
    required this.onTap,
  });

  final String imageUrl;
  final String title;
  final String? location;
  final String? type;
  final String? model;
  final String? price;
  final String? date;
  final String? rating;
  final int? productId;
  final bool initialIsFavourite;

  /// Ads flagged `is_urgent` get the red urgent pill.
  final bool isUrgent;

  /// Ads with `status == 3` get the yellow "featured" pill.
  final bool featured;

  /// Total views, shown next to the date when the API provides it.
  final int? views;

  final double imageHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.fromBorderSide(_cardBorder),
          boxShadow: _cardShadow,
        ),
        // Grid cells have a fixed height (mainAxisExtent 235). When the
        // details (location + price + date, or large font scale) need more
        // room, the image gives up height instead of the card overflowing.
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _shrinkableImage(
                bounded: constraints.hasBoundedHeight,
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0.r),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                          bottom: Radius.circular(16),
                        ),
                        child: CustomNetWorkImage(
                          imageUrl: imageUrl,
                          raduis: 0,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: imageHeight,
                        ),
                      ),
                    ),
                    if (productId != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: MinimalHeart(
                          productId: productId,
                          initialIsFavourite: initialIsFavourite,
                        ),
                      ),
                    if (isUrgent || featured)
                      Positioned(
                        top: 16,
                        left: 8,
                        // Leave room for the heart so pills wrap instead of
                        // sliding underneath it.
                        right: productId != null ? 52 : 8,
                        child: ProductBadges(
                          isUrgent: isUrgent,
                          featured: featured,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Fixed title height (2 lines) so all cards stay equal,
                    // no jitter / no extra space when title is short.
                    SizedBox(
                      height: 32,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    // Location takes space ONLY when it exists.
                    if (_hasValue(location)) ...[
                      const SizedBox(height: 3),
                      locationRow(location),
                    ],
                    const SizedBox(height: 4),
                    if (_hasValue(price) ||
                        (_hasValue(rating) && rating != '-'))
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              price ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          if (_hasValue(rating) && rating != '-')
                            ratingChip(rating!),
                        ],
                      ),
                    if (_hasValue(date) || (views ?? 0) > 0) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (_hasValue(date))
                            Expanded(
                              child: Text(
                                date!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          if ((views ?? 0) > 0) ProductViewsLabel(views: views),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Keeps the image at [imageHeight] when it fits; inside a fixed-height
  /// cell it may shrink so the details below always fit. Unbounded parents
  /// (no fixed height) get the image as-is, since Flexible needs a bound.
  static Widget _shrinkableImage({
    required bool bounded,
    required Widget child,
  }) => bounded ? Flexible(child: child) : child;
}
