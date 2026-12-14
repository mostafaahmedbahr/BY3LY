import 'package:flutter/material.dart';

import 'search_filter_button.dart';
import 'search_text_field.dart';

class SearchHeader extends StatelessWidget {
  const SearchHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: SearchTextField()),
        SizedBox(width: 10),
        SearchFilterButton(),
      ],
    );
  }
}
