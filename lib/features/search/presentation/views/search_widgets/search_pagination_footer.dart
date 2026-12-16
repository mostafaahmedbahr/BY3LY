import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/search_cubit.dart';
import '../../view_model/search_states.dart';

/// Loader while the next page loads, or its error with a retry button.
class SearchPaginationFooter extends StatelessWidget {
  const SearchPaginationFooter({super.key, required this.state});

  final SearchStates state;

  @override
  Widget build(BuildContext context) {
    final current = state;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: current is SearchPaginationErrorState
          ? _RetryFooter(error: current.error)
          : const _LoadingFooter(),
    );
  }
}

class _LoadingFooter extends StatelessWidget {
  const _LoadingFooter();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
    );
  }
}

class _RetryFooter extends StatelessWidget {
  const _RetryFooter({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          error,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12),
        ),
        TextButton(
          onPressed: context.read<SearchCubit>().loadMore,
          child: Text(
            context.tr(LocaleKeys.retry),
            style: TextStyle(color: context.colors.accent),
          ),
        ),
      ],
    );
  }
}
