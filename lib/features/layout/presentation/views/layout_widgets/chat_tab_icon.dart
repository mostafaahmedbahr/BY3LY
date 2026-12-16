import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_states.dart';
import 'package:by3ly/features/chat/presentation/view_model/chat_unread_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Chat tab icon with the unread conversations badge.
class ChatTabIcon extends StatelessWidget {
  const ChatTabIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatUnreadCubit, ChatUnreadStates>(
      builder: (context, _) {
        final unread = context.read<ChatUnreadCubit>().count;
        return Badge(
          isLabelVisible: unread > 0,
          label: Text(
            unread > 99 ? '99+' : '$unread',
            style: const TextStyle(fontSize: 10),
          ),
          backgroundColor: AppColors.redColor,
          child: const Icon(CupertinoIcons.chat_bubble),
        );
      },
    );
  }
}
