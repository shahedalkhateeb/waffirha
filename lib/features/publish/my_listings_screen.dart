import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../../domain/entities/listing.dart';
import '../deal/deal_copy.dart';
import '../listing/listings_state_view.dart';
import '../listing/listings_view_model.dart';
import 'boost_screen.dart';
import 'create_listing_screen.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  static String _count(int n) => switch (n) {
    1 => 'إعلان واحد',
    2 => 'إعلانان',
    >= 3 && <= 10 => '${ArabicFormat.number(n)} إعلانات',
    _ => '${ArabicFormat.number(n)} إعلان',
  };

  @override
  Widget build(BuildContext context) {
    final listings = context.watch<ListingsViewModel>();
    final mine = listings.mine;

    return ScreenLayout(
      title: 'إعلاناتي',
      footer: [
        PrimaryButton(
          'إضافة إعلان',
          icon: AppIcons.plus,
          onPressed: () => AppNavigator.push<void>(context, const CreateListingScreen()),
        ),
        const FooterHint('الترويج اختياري لكل إعلان'),
      ],
      children: [
        Row(
          children: [
            Expanded(child: Text('إعلانات منشورة', style: AppText.title.copyWith(fontSize: 18))),
            if (mine.isNotEmpty) StatusPill(_count(mine.length)),
          ],
        ),
        const SizedBox(height: 16),
        if (mine.isEmpty)
          ListingsStateView(viewModel: listings)
        else
          for (final item in mine)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MyListingCard(item),
            ),
      ],
    );
  }
}

class _MyListingCard extends StatelessWidget {
  const _MyListingCard(this.listing);

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Column(
              children: [
                AppImage(listing.image, width: 104, height: 80),
                const SizedBox(height: 6),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SoftButton(
                    'Bump',
                    icon: AppIcons.arrowUp,
                    onPressed: () => AppNavigator.push<void>(context, const BoostScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(listing.title, style: AppText.label.copyWith(fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  DealCopy.price(listing),
                  style: AppText.label.copyWith(fontSize: 13, color: AppColors.primary),
                ),
                const SizedBox(height: 34),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        listing.type == ListingType.sale
                            ? listing.type.badge
                            : listing.type.singular,
                        style: AppText.small,
                      ),
                    ),
                    const StatusPill('منشور', tone: PillTone.success),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
