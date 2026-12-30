import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/surfaces.dart';
import '../../domain/entities/listing.dart';
import '../deal/deal_copy.dart';
import '../listing/listing_details_screen.dart';
import '../listing/listings_state_view.dart';
import '../listing/listings_view_model.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listings = context.watch<ListingsViewModel>();
    final results = listings.searchResults;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      children: [
        Row(
          children: [
            Expanded(child: Text('استكشف', style: AppText.display)),
            const StatusPill('غزة'),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _search,
          onChanged: listings.search,
          textInputAction: TextInputAction.search,
          style: AppText.body,
          decoration: InputDecoration(
            hintText: 'الخدمات والمنتجات والإيجارات في غزة',
            fillColor: AppColors.surface,
            prefixIcon: const Icon(AppIcons.search, size: 20, color: AppColors.primary),
            suffixIcon: listings.query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'مسح البحث',
                    onPressed: () {
                      _search.clear();
                      listings.search('');
                    },
                    icon: const Icon(AppIcons.close, size: 18, color: AppColors.muted),
                  ),
          ),
        ),
        const SizedBox(height: 18),
        if (results.isEmpty)
          ListingsStateView(viewModel: listings, emptyText: 'ما لقينا إعلانات بهالاسم. جرّبي كلمة ثانية.')
        else
          for (final item in results)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ResultCard(item),
            ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(this.listing);

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: () => AppNavigator.push<void>(context, ListingDetailsScreen(listing: listing)),
      child: Row(
        children: [
          AppImage(listing.image, width: 104, height: 100),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${listing.category}  •  ${listing.area}', style: AppText.small),
                const SizedBox(height: 4),
                Text(listing.title, style: AppText.heading),
                const SizedBox(height: 4),
                Text(
                  DealCopy.price(listing),
                  style: AppText.label.copyWith(fontSize: 13, color: AppColors.primary),
                ),
              ],
            ),
          ),
          const Icon(AppIcons.chevronLeft, size: 20, color: AppColors.primary),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
