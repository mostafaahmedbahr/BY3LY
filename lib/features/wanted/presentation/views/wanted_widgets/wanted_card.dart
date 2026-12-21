import 'package:by3ly/core/shared_widgets/product_cards.dart';
import 'package:flutter/material.dart';

import '../../../data/models/wanted_model.dart';
import '../wanted_navigation.dart';

/// A request in a list: the app's product row card without a price.
class WantedCard extends StatelessWidget {
  const WantedCard({super.key, required this.wanted});

  final WantedModel wanted;

  @override
  Widget build(BuildContext context) {
    return ProductRowCard(
      imageUrl: wanted.image ?? '',
      title: wanted.name ?? '',
      location: wanted.location,
      type: wanted.category,
      model: wanted.subCategory,
      date: wanted.day,
      onTap: () => WantedNavigation.openDetails(context, wanted.id),
    );
  }
}
