import 'package:flutter/material.dart';

import '../center_dropdown.dart';
import '../city_dropdown.dart';

class LocationStep extends StatelessWidget {
  const LocationStep({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [CityDropdown(), SizedBox(height: 12), CenterDropdown()],
    );
  }
}
