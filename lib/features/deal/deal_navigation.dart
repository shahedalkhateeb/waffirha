import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/widgets/screen_layout.dart';
import '../../domain/entities/deal.dart';
import '../../domain/entities/listing.dart';
import '../chat/chat_screen.dart';
import 'agreement_screen.dart';
import 'declined_screen.dart';
import 'deals_view_model.dart';
import 'pending_screen.dart';

/// The right screen for the current state of a deal.
Widget screenForDeal(Deal deal) => switch (deal.status) {
  DealStatus.agreed => AgreementScreen(dealId: deal.id),
  DealStatus.declined => const DeclinedScreen(),
  DealStatus.countered => PendingScreen(dealId: deal.id),
  _ => ChatScreen(dealId: deal.id),
};

Future<void> openConversation(BuildContext context, Listing listing) async {
  final deal = await context.read<DealsViewModel>().open(listing);
  if (context.mounted) AppNavigator.push<void>(context, screenForDeal(deal));
}

/// Opens a deal and sends its request in one step (venue and tool rental).
Future<void> openWithRequest(BuildContext context, Listing listing, DealRequest request) async {
  final deals = context.read<DealsViewModel>();
  final deal = await deals.open(listing);
  if (deal.status == DealStatus.draft) {
    final sent = await deals.sendRequest(deal.id, request);
    if (!sent) {
      if (context.mounted) showMessage(context, actionFailedMessage);
      return;
    }
  }
  if (context.mounted) AppNavigator.push<void>(context, screenForDeal(deals.byId(deal.id)));
}

/// Runs a deal action, then shows the screen that matches the new state.
Future<void> runAndShowResult(
  BuildContext context,
  String dealId,
  Future<bool> Function(String id) action,
) async {
  final deals = context.read<DealsViewModel>();
  final succeeded = await action(dealId);
  if (!context.mounted) return;
  if (succeeded) {
    AppNavigator.pushFromRoot(context, screenForDeal(deals.byId(dealId)));
  } else {
    showMessage(context, actionFailedMessage);
  }
}
