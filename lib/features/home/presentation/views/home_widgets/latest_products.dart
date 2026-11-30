import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import '../../../data/models/home_model.dart';
import '../all_latest_view.dart';
import 'latest_products_list.dart';
import 'section_header.dart';

/// Latest-arrivals section emitted as slivers so the parent CustomScrollView
/// keeps the grid lazy, exactly like the best-view section above it.
class LatestProducts extends StatelessWidget {
  const LatestProducts({super.key, required this.latest});

  final List<Latest> latest;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 20),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverList(
            delegate: SliverChildListDelegate([
              SectionHeader(
                title: context.tr(LocaleKeys.latest),
                actionLabel: context.tr(LocaleKeys.seeAll),
                onAction: () => Navigator.push(
                  context,
                  PageTransition(
                    type: PageTransitionType.fade,
                    child: AllLatestView(latest: latest),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ]),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: LatestProductsList(latest: latest),
          ),
        ],
      ),
    );
  }
}
