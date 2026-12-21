import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/advertisements/presentation/views/advertisements_widgets/my_ads_loading.dart';
import 'package:by3ly/features/advertisements/presentation/views/advertisements_widgets/my_ads_states_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/wanted_cubit.dart';
import '../../view_model/wanted_states.dart';
import 'wanted_card.dart';
import 'wanted_empty.dart';
import 'wanted_list_header.dart';

/// Search and filters on top, then the paginated requests.
class WantedListViewBody extends StatelessWidget {
  const WantedListViewBody({super.key});

  /// Start loading the next page this many pixels before the bottom.
  static const double _loadMoreThreshold = 300;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WantedCubit>();
    return Column(
      children: [
        if (!cubit.mine) const WantedListHeader(),
        Expanded(
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < _loadMoreThreshold) {
                cubit.loadMore();
              }
              return false;
            },
            child: RefreshIndicator(
              color: AppColors.mainColor,
              onRefresh: cubit.fetch,
              child: BlocBuilder<WantedCubit, WantedState>(
                builder: (context, state) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  // The bottom room keeps the last card above the button.
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                  children: _content(cubit, state),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _content(WantedCubit cubit, WantedState state) {
    switch (state.status) {
      case WantedStatus.loading:
        return const [MyAdsLoading()];
      case WantedStatus.failure:
        return [
          const SizedBox(height: 40),
          CustomErrorWidget(error: state.error, onTap: cubit.fetch),
        ];
      case WantedStatus.success:
        if (state.items.isEmpty) return const [WantedEmpty()];
        return [
          for (final wanted in state.items)
            Padding(
              key: ValueKey(wanted.id),
              padding: const EdgeInsets.only(bottom: 12),
              child: WantedCard(wanted: wanted),
            ),
          if (state.isLoadingMore)
            const MyAdsLoadingMore()
          else if (state.error case final error?)
            MyAdsLoadMoreError(error: error, onRetry: cubit.loadMore),
        ];
    }
  }
}
