import 'package:flutter/material.dart';

import '../category_dropdown.dart';
import '../sub_category_dropdown.dart';

class CategoryStep extends StatelessWidget {
  const CategoryStep({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        CategoryDropdown(),
        SizedBox(height: 12),
        SubCategoryDropdown(),
      ],
    );
  }
}
