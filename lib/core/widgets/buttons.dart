import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onPressed, this.icon, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        disabledBackgroundColor: AppColors.primary.withValues(alpha: .55),
        foregroundColor: AppColors.white,
        disabledForegroundColor: AppColors.white,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: AppText.label,
      ),
      child: Row(
        children: [
          if (icon != null) const SizedBox(width: 22),
          Expanded(child: Text(label, textAlign: TextAlign.center)),
          if (icon != null)
            SizedBox(
              width: 22,
              child: isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                    )
                  : Icon(icon, size: 20),
            ),
        ],
      ),
    );
  }
}

class SoftButton extends StatelessWidget {
  const SoftButton(this.label, {super.key, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.primarySoft,
        foregroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppText.label.copyWith(fontSize: 13),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 8)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

class DangerButton extends StatelessWidget {
  const DangerButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.danger,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        side: const BorderSide(color: Color(0xFFF3D3DC)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppText.label.copyWith(fontSize: 13),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

class LinkButton extends StatelessWidget {
  const LinkButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: AppText.label.copyWith(fontSize: 13),
      ),
      child: Text(label),
    );
  }
}

/// Accept / edit / reject, shared by all offer cards.
class OfferActions extends StatelessWidget {
  const OfferActions({
    super.key,
    required this.acceptLabel,
    required this.editLabel,
    required this.onAccept,
    required this.onEdit,
    required this.onReject,
    this.acceptIcon,
    this.isBusy = false,
  });

  final String acceptLabel;
  final String editLabel;
  final IconData? acceptIcon;
  final VoidCallback onAccept;
  final VoidCallback onEdit;
  final VoidCallback onReject;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PrimaryButton(acceptLabel, icon: acceptIcon, isLoading: isBusy, onPressed: onAccept),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(flex: 5, child: SoftButton(editLabel, onPressed: isBusy ? null : onEdit)),
            const SizedBox(width: 10),
            Expanded(flex: 4, child: DangerButton('رفض العرض', onPressed: isBusy ? null : onReject)),
          ],
        ),
      ],
    );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background = Colors.transparent,
    this.isCircle = false,
  });

  /// The design keeps the arrow pointing right, which is "back" in Arabic.
  const RoundIconButton.back({super.key, required this.onPressed, this.background = AppColors.surface, this.isCircle = false})
    : icon = AppIcons.arrowRight,
      tooltip = 'رجوع';

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color background;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 21, color: AppColors.ink),
      style: IconButton.styleFrom(
        backgroundColor: background,
        fixedSize: const Size.square(44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isCircle ? 22 : 12)),
      ),
    );
  }
}
