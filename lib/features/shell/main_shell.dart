import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../account/account_screen.dart';
import '../deal/deals_view_model.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../messages/messages_screen.dart';
import '../publish/create_listing_screen.dart';
import 'shell_view_model.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final shell = context.watch<ShellViewModel>();
    return PopScope(
      canPop: shell.tab == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.select(AppTab.home);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: shell.tab.index,
            children: const [HomeScreen(), ExploreScreen(), MessagesScreen(), AccountScreen()],
          ),
        ),
        bottomNavigationBar: _NavBar(selected: shell.tab, onSelect: shell.select),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.selected, required this.onSelect});

  final AppTab selected;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final hasUnread = context.select((DealsViewModel vm) => vm.hasUnread);

    Widget tab(AppTab value, IconData icon, String label, {bool dot = false}) => Expanded(
      child: _NavItem(
        icon: icon,
        label: label,
        isSelected: selected == value,
        showDot: dot,
        onTap: () => onSelect(value),
      ),
    );

    return Material(
      color: AppColors.white,
      shape: const Border(top: BorderSide(color: AppColors.border)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Row(
            children: [
              tab(AppTab.home, AppIcons.house, 'الرئيسية'),
              tab(AppTab.explore, AppIcons.search, 'استكشف'),
              Expanded(
                child: _NavItem(
                  icon: AppIcons.plus,
                  label: 'أضف إعلان',
                  isSelected: true,
                  isAction: true,
                  onTap: () => AppNavigator.push<void>(context, const CreateListingScreen()),
                ),
              ),
              tab(AppTab.messages, AppIcons.messagesSquare, 'الرسائل', dot: hasUnread),
              tab(AppTab.account, AppIcons.circleUserRound, 'حسابي'),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isAction = false,
    this.showDot = false,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isAction;
  final bool showDot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = isAction
        ? AppColors.primary
        : (isSelected ? AppColors.primarySoft : Colors.transparent);
    return Semantics(
      button: true,
      selected: isSelected && !isAction,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 46,
              child: Center(
                child: Container(
                  width: isAction ? 46 : 50,
                  height: isAction ? 46 : 36,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(isAction ? 14 : 18),
                  ),
                  child: Badge(
                    isLabelVisible: showDot,
                    smallSize: 8,
                    backgroundColor: AppColors.primary,
                    alignment: const Alignment(.4, -.6),
                    child: Center(
                      child: Icon(
                        icon,
                        size: 22,
                        color: isAction
                            ? AppColors.white
                            : (isSelected ? AppColors.primary : AppColors.muted),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.small.copyWith(
                fontSize: 11,
                color: isSelected ? AppColors.primary : AppColors.muted,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
