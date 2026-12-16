import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter/material.dart';

import 'fav_widgets/fav_app_bar.dart';
import 'fav_widgets/fav_view_body.dart';

/// The [FavCubit] is app-wide (provided in MyApp): hearts on every product
/// card read from it, so this screen only consumes it.
class FavView extends StatelessWidget {
  const FavView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: const FavAppBar(),
      body: const FavViewBody(),
    );
  }
}
