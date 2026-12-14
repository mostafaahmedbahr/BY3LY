import 'package:flutter/material.dart';

import 'see_all_best_view_grid.dart';

class SeeAllBestViewBody extends StatelessWidget {
  const SeeAllBestViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: SeeAllBestViewGrid(),
    );
  }
}
