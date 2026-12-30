import 'package:flutter/material.dart';

import '../app_navigator.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import 'buttons.dart';

/// Page with an optional header, scrollable content and a footer that stays
/// at the bottom of the screen.
class ScreenLayout extends StatelessWidget {
  const ScreenLayout({
    super.key,
    required this.children,
    this.title,
    this.footer = const [],
    this.showBack = true,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 20),
  });

  final String? title;

  /// Result screens hide back/home; the only way out is the footer.
  final bool showBack;
  final List<Widget> children;
  final List<Widget> footer;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (title != null) ScreenHeader(title: title!, showBack: showBack),
            Expanded(
              child: SingleChildScrollView(
                padding: padding,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
            ),
            if (footer.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: footer),
              ),
          ],
        ),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.showBack = true});

  final String title;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          if (showBack)
            RoundIconButton.back(onPressed: () => Navigator.of(context).maybePop())
          else
            const SizedBox(height: 44),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, textAlign: TextAlign.center, style: AppText.heading),
            ),
          ),
          if (showBack) const HomeButton(),
        ],
      ),
    );
  }
}

class HomeButton extends StatelessWidget {
  const HomeButton({super.key});

  @override
  Widget build(BuildContext context) => RoundIconButton(
    icon: AppIcons.house,
    tooltip: 'الرئيسية',
    onPressed: () => AppNavigator.backToHome(context),
  );
}

class FooterHint extends StatelessWidget {
  const FooterHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(text, textAlign: TextAlign.center, style: AppText.small.copyWith(fontSize: 11.5)),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 12),
    child: Row(
      children: [
        Expanded(child: Text(text, style: AppText.heading)),
        ?trailing,
      ],
    ),
  );
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text, style: AppText.body.copyWith(color: AppColors.white, fontSize: 13)),
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
}

const actionFailedMessage = 'ما زبطت العملية. تأكدي من الاتصال وجرّبي مرة ثانية.';
