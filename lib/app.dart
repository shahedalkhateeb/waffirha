import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'domain/repositories/deal_repository.dart';
import 'domain/repositories/listing_repository.dart';
import 'domain/repositories/store_repository.dart';
import 'features/deal/deals_view_model.dart';
import 'features/listing/listings_view_model.dart';
import 'features/shell/main_shell.dart';
import 'features/shell/shell_view_model.dart';
import 'features/store/store_view_model.dart';

class WaffirhaApp extends StatelessWidget {
  const WaffirhaApp({super.key, required this.listings, required this.deals, required this.store});

  final ListingRepository listings;
  final DealRepository deals;
  final StoreRepository store;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DealRepository>(create: (_) => deals, dispose: (_, repository) => repository.dispose()),
        ChangeNotifierProvider(create: (_) => ShellViewModel()),
        ChangeNotifierProvider(create: (_) => ListingsViewModel(listings)..load()),
        ChangeNotifierProvider(create: (context) => DealsViewModel(context.read<DealRepository>())),
        ChangeNotifierProvider(create: (_) => StoreViewModel(store)..load()),
      ],
      child: MaterialApp(
        title: 'وفّرها',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const MainShell(),
      ),
    );
  }
}
