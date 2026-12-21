import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import 'add_wanted_view.dart';
import 'wanted_details_view.dart';
import 'wanted_list_view.dart';

/// Opens the wanted screens. The lists refresh themselves through
/// `WantedChanges`, so no result is returned.
abstract final class WantedNavigation {
  static void openList(BuildContext context) =>
      _push(context, const WantedListView());

  static Future<void> openMine(BuildContext context) =>
      _pushForMember(context, const WantedListView.mine());

  static Future<void> openAdd(BuildContext context) =>
      _pushForMember(context, const AddWantedView());

  static void openDetails(BuildContext context, int? wantedId) {
    if (wantedId == null) return;
    _push(context, WantedDetailsView(wantedId: wantedId));
  }

  /// Visitors are asked to log in first.
  static Future<void> _pushForMember(BuildContext context, Widget page) async {
    if (!await GuestGuard.requireLogin(context)) return;
    if (context.mounted) _push(context, page);
  }

  static void _push(BuildContext context, Widget page) {
    Navigator.push(
      context,
      PageTransition(type: PageTransitionType.fade, child: page),
    );
  }
}
