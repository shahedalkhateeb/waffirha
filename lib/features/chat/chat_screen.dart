import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../../domain/entities/deal.dart';
import '../../domain/entities/listing.dart';
import '../deal/counter_offer_screen.dart';
import '../deal/deal_copy.dart';
import '../deal/deal_navigation.dart';
import '../deal/deals_view_model.dart';
import 'widgets/message_bubble.dart';
import 'widgets/offer_card.dart';
import 'widgets/print_request_panel.dart';
import 'widgets/price_proposal_panel.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.dealId});

  final String dealId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scroll = ScrollController();
  DealStatus? _lastStatus;

  /// Venue offers arrive folded and open on demand.
  bool _isVenueOfferOpen = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onStatus(Deal deal) {
    if (deal.status == _lastStatus) return;
    _lastStatus = deal.status;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (deal.isUnread) context.read<DealsViewModel>().markRead(deal.id);
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(DealRequest request) async {
    final sent = await context.read<DealsViewModel>().sendRequest(widget.dealId, request);
    if (!sent && mounted) showMessage(context, actionFailedMessage);
  }

  @override
  Widget build(BuildContext context) {
    final deals = context.watch<DealsViewModel>();
    final deal = deals.byId(widget.dealId);
    final copy = DealCopy(deal);
    _onStatus(deal);

    final hasOffer = deal.status == DealStatus.offered;
    final isVenue = copy.flow == DealFlow.venue;
    final showOffer = hasOffer && (!isVenue || _isVenueOfferOpen);

    return Scaffold(
      backgroundColor: AppColors.chatBackground,
      body: Column(
        children: [
          _ChatHeader(listing: deal.listing),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              children: [
                _ListingStrip(copy: copy),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text('اليوم', textAlign: TextAlign.center, style: AppText.small),
                ),
                if (!(isVenue && _isVenueOfferOpen))
                  for (final message in deal.messages) MessageBubble(message: message),
                if (deal.status == DealStatus.requested)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'بانتظار ردّ ${deal.listing.ownerCaption}...',
                      textAlign: TextAlign.center,
                      style: AppText.small,
                    ),
                  ),
                if (hasOffer && !showOffer)
                  _VenueOfferTeaser(onOpen: () => setState(() => _isVenueOfferOpen = true)),
                if (showOffer)
                  OfferCard(
                    copy: copy,
                    isBusy: deals.isBusy,
                    onAccept: () => runAndShowResult(context, deal.id, deals.acceptOffer),
                    onReject: () => runAndShowResult(context, deal.id, deals.declineOffer),
                    onEdit: () => AppNavigator.push<void>(
                      context,
                      CounterOfferScreen(dealId: deal.id),
                    ),
                  ),
              ],
            ),
          ),
          if (deal.status == DealStatus.draft)
            switch (copy.flow) {
              DealFlow.printing => PrintRequestPanel(onSend: _send, isBusy: deals.isBusy),
              DealFlow.purchase => PriceProposalPanel(
                listing: deal.listing,
                onSend: _send,
                isBusy: deals.isBusy,
              ),
              // These flows send the request before the chat opens.
              _ => const SizedBox.shrink(),
            },
        ],
      ),
    );
  }
}

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const Border(bottom: BorderSide(color: AppColors.border)),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
          child: Row(
            children: [
              RoundIconButton.back(
                background: Colors.transparent,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 6),
              AppImage(listing.image, width: 50, height: 50, radius: 25),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.flow == DealFlow.venue ? listing.fullTitle : listing.ownerName,
                      style: AppText.heading,
                    ),
                    Text(listing.ownerSubtitle, style: AppText.small.copyWith(fontSize: 11.5)),
                  ],
                ),
              ),
              const HomeButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListingStrip extends StatelessWidget {
  const _ListingStrip({required this.copy});

  final DealCopy copy;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 14,
      child: Row(
        children: [
          Icon(copy.stripIcon, size: 22, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(copy.stripTitle, style: AppText.label)),
          Text(
            copy.stripTrailing,
            style: AppText.label.copyWith(fontSize: 13, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _VenueOfferTeaser extends StatelessWidget {
  const _VenueOfferTeaser({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: AppCard(
        borderColor: AppColors.primaryBorder,
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const IconTile(AppIcons.mailOpen),
                const SizedBox(width: 12),
                Expanded(child: Text('وصلك عرض حجز', style: AppText.heading)),
              ],
            ),
            const SizedBox(height: 10),
            Text('بانتظار قرارك', style: AppText.small),
            const SizedBox(height: 14),
            PrimaryButton('مراجعة العرض', icon: AppIcons.arrowLeft, onPressed: onOpen),
          ],
        ),
      ),
    );
  }
}
