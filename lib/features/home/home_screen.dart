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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final listings = context.watch<ListingsViewModel>();
    final items = listings.feed;

    return RefreshIndicator(
      onRefresh: listings.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        children: [
          const _TopBar(),
          const SizedBox(height: 14),
          Text('قريب منك', style: AppText.display),
          Text('خدمات   •   بيع وشراء   •   إيجار', style: AppText.small),
          const SizedBox(height: 14),
          if (items.isEmpty)
            ListingsStateView(viewModel: listings)
          else
            for (var i = 0; i < items.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _ListingCard(items[i])),
                      const SizedBox(width: 14),
                      Expanded(
                        child: i + 1 < items.length
                            ? _ListingCard(items[i + 1])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 4),
          Text(
            'البحث والنشر والتواصل مجانًا عند الإطلاق',
            textAlign: TextAlign.center,
            style: AppText.small.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: 4),
          Text(
            'ترويج الإعلان اختياري بـ ٥ شواكل لمدة ٧ أيام',
            textAlign: TextAlign.center,
            style: AppText.smallBold.copyWith(fontSize: 11.5, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(AppIcons.shoppingBag, size: 30, color: AppColors.primary),
        const SizedBox(width: 10),
        Text('وفّرها', style: AppText.display.copyWith(fontSize: 26, color: AppColors.primary)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(AppIcons.mapPin, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text('غزة', style: AppText.label.copyWith(fontSize: 13, color: AppColors.primary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard(this.listing);

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => AppNavigator.push<void>(context, ListingDetailsScreen(listing: listing)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1.32,
                child: AppImage(listing.image, radius: 16),
              ),
              PositionedDirectional(
                top: 10,
                start: 10,
                child: StatusPill(listing.type.badge, tone: PillTone.white, minWidth: 70),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  listing.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label.copyWith(fontSize: 15),
                ),
                Text(
                  listing.cardPlace,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.small.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DealCopy.price(listing),
                        style: AppText.label.copyWith(fontSize: 13, color: AppColors.primary),
                      ),
                    ),
                    const Icon(AppIcons.chevronLeft, size: 18, color: AppColors.primary),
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
