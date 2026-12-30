import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/shell/shell_view_model.dart';

/// Navigation shortcuts shared by all screens.
abstract final class AppNavigator {
  static Future<T?> push<T>(BuildContext context, Widget screen) =>
      Navigator.of(context).push<T>(_route(screen));

  static void replace(BuildContext context, Widget screen) =>
      Navigator.of(context).pushReplacement(_route<void>(screen));

  /// Opens [screen] with only the main tabs behind it, so that finished steps
  /// can't be reached again with the back button.
  static void pushFromRoot(BuildContext context, Widget screen) =>
      Navigator.of(context).pushAndRemoveUntil(_route<void>(screen), (route) => route.isFirst);

  static void backToTab(BuildContext context, AppTab tab) {
    context.read<ShellViewModel>().select(tab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  static void backToHome(BuildContext context) => backToTab(context, AppTab.home);

  static MaterialPageRoute<T> _route<T>(Widget screen) =>
      MaterialPageRoute<T>(builder: (_) => screen);
}
