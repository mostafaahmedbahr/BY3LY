import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/shared_widgets/premium_app_bar.dart';
import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/chatbot_repo.dart';
import '../view_model/chatbot_cubit.dart';
import '../view_model/chatbot_states.dart';
import 'chatbot_widgets/chatbot_web_view.dart';

/// "مساعد بيعلي": the assistant page inside the app. Needs a signed-in user.
class ChatbotView extends StatelessWidget {
  const ChatbotView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatbotCubit(getIt.get<ChatbotRepo>())..fetch(),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: premiumAppBar(
          title: context.tr(LocaleKeys.chatbot),
          icon: Icons.smart_toy_outlined,
          titleSpacing: 0,
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<ChatbotCubit, ChatbotStates>(
            builder: (context, state) => switch (state) {
              ChatbotLoading() => const CustomLoading(),
              ChatbotError(:final message) => CustomErrorWidget(
                error: message,
                // A new signed url: the old one may have expired.
                onTap: context.read<ChatbotCubit>().fetch,
              ),
              ChatbotReady(:final url) => ChatbotWebView(url: url),
            },
          ),
        ),
      ),
    );
  }
}
