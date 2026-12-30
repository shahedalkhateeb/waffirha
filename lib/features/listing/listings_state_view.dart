import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/surfaces.dart';
import 'listings_view_model.dart';

/// Loading, error and empty states of a listing collection.
class ListingsStateView extends StatelessWidget {
  const ListingsStateView({super.key, required this.viewModel, this.emptyText = 'لسّه ما في إعلانات.'});

  final ListingsViewModel viewModel;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    final error = viewModel.error;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          IconTile(error == null ? AppIcons.search : AppIcons.info, size: 60),
          const SizedBox(height: 14),
          Text(error ?? emptyText, textAlign: TextAlign.center, style: AppText.body),
          if (error != null) LinkButton('إعادة المحاولة', onPressed: viewModel.load),
        ],
      ),
    );
  }
}
