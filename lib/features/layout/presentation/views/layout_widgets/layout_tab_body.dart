import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/features/advertisements/presentation/views/advertisements_view.dart';
import 'package:by3ly/features/chat/data/repos/chat_repository_impl.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_unread_cubit.dart';
import 'package:by3ly/features/chat/presentation/view_model/conversations_cubit.dart';
import 'package:by3ly/features/chat/presentation/views/conversations_view.dart';
import 'package:by3ly/features/home/presentation/views/home_view.dart';
import 'package:by3ly/features/profile/presentation/views/profile_view.dart';
import 'package:by3ly/features/search/presentation/views/search_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/layout_tab.dart';

/// The screen shown for the selected bottom navigation tab.
class LayoutTabBody extends StatelessWidget {
  const LayoutTabBody({
    super.key,
    required this.index,
    required this.adsTabVersion,
  });

  final int index;

  /// Bumped after an ad is published so the ads tab is rebuilt and
  /// refetches "my ads".
  final int adsTabVersion;

  @override
  Widget build(BuildContext context) {
    return switch (index) {
      LayoutTab.chat => BlocProvider(
        // ConversationsCubit is normally created by the conversations
        // route, so provide it here for the tab.
        create: (_) => ConversationsCubit(
          getIt.get<ChatRepositoryImpl>(),
          getIt.get<ChatUnreadCubit>(),
        ),
        child: const ConversationsView(),
      ),
      LayoutTab.search => const SearchView(),
      LayoutTab.ads => KeyedSubtree(
        key: ValueKey('ads_$adsTabVersion'),
        child: const AdvertisementsView(),
      ),
      LayoutTab.account => const ProfileView(),
      _ => const HomeView(),
    };
  }
}
