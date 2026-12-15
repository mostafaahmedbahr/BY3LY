import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/shared_widgets/custom_sized_box.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/fav/data/models/fav_model.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_cubit.dart';
import 'package:by3ly/features/fav/presentation/view_model/fav_states.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'fav_data_list_loading.dart';
import 'fav_empty_states.dart';
import 'fav_item_widget.dart';
import 'fav_search_field.dart';

class FavViewBody extends StatefulWidget {
  const FavViewBody({super.key});

  @override
  State<FavViewBody> createState() => _FavViewBodyState();
}

class _FavViewBodyState extends State<FavViewBody> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // The startup call may have run before login (401) or on a bad
    // network, so fetch again when the tab is opened with no data.
    // Guests never fire the request.
    if (GuestGuard.isGuest) return;
    final cubit = context.read<FavCubit>();
    if (cubit.favDataModel?.data?.favourites == null) {
      cubit.getFavData();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onStateChanged(BuildContext context, FavStates state) {
    switch (state) {
      case RemoveProductFromFavSuccess(:final removeProductFromFavModel):
        final message = removeProductFromFavModel.message?.trim() ?? '';
        Toast.showSuccessToast(
          context: context,
          msg: message.isNotEmpty
              ? message
              : context.tr(LocaleKeys.removedFromFav),
        );
      case RemoveProductFromFavError(:final message) ||
          FavToggleError(:final message):
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Favourites are account-scoped: guests see the standard wall.
    if (GuestGuard.isGuest) return const GuestPlaceholder();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        children: [
          FavSearchField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
          ),
          const CustomSizedBox(height: 16),
          Expanded(
            child: BlocConsumer<FavCubit, FavStates>(
              listener: _onStateChanged,
              builder: _buildContent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, FavStates state) {
    final cubit = context.read<FavCubit>();
    final favourites = cubit.favDataModel?.data?.favourites;

    // Only show loading/error when there is nothing cached to display:
    // background refreshes after a toggle must not flash the list away.
    if (favourites == null) {
      if (state is GetFavDataError) {
        return CustomErrorWidget(error: state.message, onTap: cubit.getFavData);
      }
      if (state is GetFavDataLoading) return const FavDataListLoading();
    }

    final query = _searchController.text;
    final items = (favourites ?? const <Favourites>[])
        .where((f) => f.matches(query))
        .toList();
    if (items.isEmpty) {
      // Distinguish "search found nothing" from "nothing saved".
      return query.trim().isNotEmpty
          ? const FavNoResults()
          : const FavEmptyView();
    }

    return RefreshIndicator(
      onRefresh: cubit.getFavData,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 2),
        itemCount: items.length,
        itemBuilder: (context, index) => FavItemWidget(favourite: items[index]),
        separatorBuilder: (context, index) => const SizedBox(height: 14),
      ),
    );
  }
}
