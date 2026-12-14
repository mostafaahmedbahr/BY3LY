import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

/// Opens [page] sliding in, as the account screen links do.
void pushProfilePage(BuildContext context, Widget page) {
  Navigator.push(
    context,
    PageTransition(type: PageTransitionType.rightToLeft, child: page),
  );
}
