import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';

import '../view_model/chat_states.dart';
import '../view_model/chat_unread_cubit.dart';
import '../view_model/conversations_cubit.dart';
import 'conversations_widgets/conversations_view_body.dart';

class ConversationsView extends StatelessWidget {
  const ConversationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        surfaceTintColor: AppColors.mainColor,
        shadowColor: AppColors.mainColor,
        title: Row(
          children: [
            Text(
              context.tr(LocaleKeys.conversations),
              style: TextStyle(
                color: context.colors.text,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 10),
            BlocBuilder<ChatUnreadCubit, ChatUnreadStates>(
              builder: (context, state) {
                final unread = context.read<ChatUnreadCubit>().count;
                if (unread <= 0) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.redColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : '$unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: context.tr(LocaleKeys.refresh),
            onPressed: () => context.read<ConversationsCubit>().refresh(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: const ConversationsViewBody(),
    );
  }
}
