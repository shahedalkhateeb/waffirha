import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppText {
  static const _base = TextStyle(
    fontFamily: 'NotoSansArabic',
    fontFamilyFallback: ['NotoSansLatin'],
    color: AppColors.ink,
    height: 1.5,
  );

  static final display = _base.copyWith(fontSize: 24, fontWeight: FontWeight.w700);
  static final title = _base.copyWith(fontSize: 20, fontWeight: FontWeight.w700);
  static final heading = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w700);
  static final label = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w700);
  static final body = _base.copyWith(fontSize: 14, height: 1.7);
  static final small = _base.copyWith(fontSize: 12, color: AppColors.muted);
  static final smallBold = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w700);
  static final price = _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );
}
