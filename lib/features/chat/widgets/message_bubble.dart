import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_format.dart';
import '../../../domain/entities/deal.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    final file = message.file;
    final accent = mine ? AppColors.primary : AppColors.muted;

    // As in the design: my messages sit on the left, the owner's on the right.
    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          minWidth: 180,
          maxWidth: MediaQuery.sizeOf(context).width * .76,
        ),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.primarySoft : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: mine ? null : Border.all(color: AppColors.border),
        ),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (file != null) ...[
                Row(
                  children: [
                    const Icon(AppIcons.fileText, size: 20, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(file.name, style: AppText.label)),
                  ],
                ),
                Text(ArabicFormat.pages(file.pages), style: AppText.small),
                const SizedBox(height: 6),
              ],
              Text(
                message.text,
                style: AppText.body.copyWith(fontSize: 13, color: mine ? const Color(0xFF4A1475) : null),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    ArabicFormat.stamp(message.sentAt),
                    style: AppText.small.copyWith(fontSize: 10.5, color: accent),
                  ),
                  if (mine) ...[
                    const SizedBox(width: 4),
                    Icon(AppIcons.checkCheck, size: 14, color: accent),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
