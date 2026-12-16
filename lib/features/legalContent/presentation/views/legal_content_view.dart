import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/legal_content_model.dart';
import '../view_model/legal_content_cubit.dart';
import 'legal_content_widgets/legal_content_app_bar.dart';
import 'legal_content_widgets/legal_content_view_body.dart';
import 'package:by3ly/features/legalContent/data/repos/legal_content_repo.dart';

/// Screen for the static pages served by the API:
/// About the app / Terms & conditions / Privacy policy.
class LegalContentView extends StatelessWidget {
  const LegalContentView({super.key, required this.type});

  final LegalContentType type;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          LegalContentCubit(getIt.get<LegalContentRepo>(), type: type)
            ..getContent(),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: LegalContentAppBar(type: type),
        body: const LegalContentViewBody(),
      ),
    );
  }
}
