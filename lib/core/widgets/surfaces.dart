import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';

/// White card with a thin border; becomes tappable when [onTap] is set.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color = AppColors.white,
    this.borderColor = AppColors.border,
    this.radius = 16,
  });

  /// Lavender highlight.
  const AppCard.soft({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.radius = 14})
    : color = AppColors.primarySoft,
      borderColor = AppColors.primarySoft;

  /// Light gray block.
  const AppCard.muted({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.radius = 14})
    : color = AppColors.surface,
      borderColor = AppColors.surface;

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.background = AppColors.primarySoft, this.color = AppColors.primary, this.size = 44});

  final IconData icon;
  final Color background;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, size: size * .48, color: color),
    );
  }
}

enum PillTone { primary, success, warning, white }

class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone = PillTone.primary, this.minWidth = 76});

  final String label;
  final PillTone tone;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      PillTone.primary => (AppColors.primarySoft, AppColors.primary),
      PillTone.success => (AppColors.successSoft, AppColors.success),
      PillTone.warning => (AppColors.warningSoft, AppColors.warning),
      PillTone.white => (AppColors.white, AppColors.primary),
    };
    return Container(
      constraints: BoxConstraints(minWidth: minWidth),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppText.smallBold.copyWith(color: foreground, fontSize: 11.5),
      ),
    );
  }
}

/// "label ........ value"
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.small.copyWith(fontSize: 13)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppText.label.copyWith(fontSize: 13, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lavender strip that closes a price summary.
class TotalStrip extends StatelessWidget {
  const TotalStrip({super.key, required this.label, required this.value, this.radius});

  final String label;
  final String value;
  final BorderRadius? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: radius ?? BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.label)),
          Text(value, style: AppText.price),
        ],
      ),
    );
  }
}

class AppImage extends StatelessWidget {
  const AppImage(this.asset, {super.key, this.width, this.height, this.radius = 12});

  final String asset;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        asset,
        width: width,
        height: height,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: height,
          color: AppColors.primarySoft,
          alignment: Alignment.center,
          child: const Icon(AppIcons.image, color: AppColors.primary),
        ),
      ),
    );
  }
}

/// Double ring with an icon, used by result and status screens.
class RingBadge extends StatelessWidget {
  const RingBadge(this.icon, {super.key, this.outer = AppColors.successSoft, this.inner = AppColors.successRing, this.color = AppColors.success});

  const RingBadge.pending({super.key})
    : icon = AppIcons.clock,
      outer = AppColors.warningSoft,
      inner = AppColors.warningRing,
      color = AppColors.warning;

  const RingBadge.declined({super.key})
    : icon = AppIcons.circleX,
      outer = AppColors.dangerSoft,
      inner = AppColors.dangerSoft,
      color = AppColors.danger;

  const RingBadge.primary(this.icon, {super.key})
    : outer = AppColors.primarySoft,
      inner = const Color(0xFFE6D5F8),
      color = AppColors.primary;

  final IconData icon;
  final Color outer;
  final Color inner;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 104,
        height: 104,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: outer, shape: BoxShape.circle),
        child: DecoratedBox(
          decoration: BoxDecoration(color: inner, shape: BoxShape.circle),
          child: Icon(icon, size: 34, color: color),
        ),
      ),
    );
  }
}

/// Icon + title + optional text inside a colored block.
class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.icon, required this.title, this.text});

  final IconData icon;
  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) {
    return AppCard.soft(
      child: Row(
        crossAxisAlignment: text == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.label.copyWith(fontSize: 13)),
                if (text != null) ...[const SizedBox(height: 4), Text(text!, style: AppText.small)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Image + title + subtitle used on top of request screens.
class ListingSummary extends StatelessWidget {
  const ListingSummary({super.key, required this.image, required this.title, required this.subtitle, this.size = 60});

  final String image;
  final String title;
  final String subtitle;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppImage(image, width: size + 8, height: size),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.heading),
              const SizedBox(height: 2),
              Text(subtitle, style: AppText.small),
            ],
          ),
        ),
      ],
    );
  }
}
