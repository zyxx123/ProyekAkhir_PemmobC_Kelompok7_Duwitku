import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import 'home_screen.dart';
import 'rates_screen.dart';
import 'stats_screen.dart';
import 'transaction_detail_screen.dart';
import 'transaction_form_screen.dart';
import 'transaction_list_screen.dart';

/// Navigasi antar layar non-tab (Form & Detail) dikumpulkan di sini.
abstract final class AppNavigator {
  static Future<void> openForm(BuildContext context, {int? transactionId, TransactionType? type}) {
    return Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TransactionFormScreen(
        transactionId: transactionId,
        initialType: type ?? TransactionType.expense,
      ),
    ));
  }

  static Future<void> openDetail(BuildContext context, int transactionId) {
    return Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TransactionDetailScreen(
        transactionId: transactionId,
        onEditClick: (id) => openForm(context, transactionId: id),
      ),
    ));
  }
}

/// Kerangka utama: 4 tab + bottom nav melayang berbentuk pil dengan tombol "Catat" di tengah.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _transactionsTab = 1;

  int _selectedIndex = 0;

  void _selectTab(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // IndexedStack menjaga state tiap tab saat berpindah
          IndexedStack(
            index: _selectedIndex,
            children: [
              HomeScreen(
                onAddTransaction: (type) => AppNavigator.openForm(context, type: type),
                onSeeAll: () => _selectTab(_transactionsTab),
                onTransactionTap: (id) => AppNavigator.openDetail(context, id),
              ),
              TransactionListScreen(onTransactionTap: (id) => AppNavigator.openDetail(context, id)),
              const StatsScreen(),
              const RatesScreen(),
            ],
          ),
          Positioned(
            left: Spacing.md,
            right: Spacing.md,
            bottom: MediaQuery.paddingOf(context).bottom + Spacing.md,
            child: _FloatingNavBar(
              selectedIndex: _selectedIndex,
              onSelected: _selectTab,
              onAddClick: () => AppNavigator.openForm(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({required this.selectedIndex, required this.onSelected, required this.onAddClick});

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAddClick;

  static const _items = [
    _NavItem(Icons.home_outlined, Icons.home_rounded, AppStrings.navHome),
    _NavItem(Icons.receipt_long_outlined, Icons.receipt_long_rounded, AppStrings.navTransactions),
    _NavItem(Icons.pie_chart_outline_rounded, Icons.pie_chart_rounded, AppStrings.navStats),
    _NavItem(Icons.currency_exchange_rounded, Icons.currency_exchange_rounded, AppStrings.navRates),
  ];

  Widget _tab(int index) {
    final item = _items[index];
    final selected = index == selectedIndex;
    final color = selected ? AppColors.lime : Colors.white.withValues(alpha: 0.65);
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: item.label,
        child: Material(
          color: selected ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onSelected(index),
            child: SizedBox(
              height: 52,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(selected ? item.selectedIcon : item.icon, color: color, size: 21),
                  const SizedBox(height: 2),
                  Text(
                    item.label,
                    maxLines: 1,
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppShapes.navBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
      decoration: ShapeDecoration(
        color: AppColors.forest.withValues(alpha: 0.92),
        shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
        shadows: [
          BoxShadow(color: AppColors.forest.withValues(alpha: 0.45), blurRadius: 40, offset: const Offset(0, 16), spreadRadius: -8),
        ],
      ),
      child: Row(
        children: [
          _tab(0),
          _tab(1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
            child: Tooltip(
              message: AppStrings.navAdd,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [AppColors.lime, AppColors.limeLight],
                  ),
                  boxShadow: [
                    BoxShadow(color: AppColors.lime.withValues(alpha: 0.45), blurRadius: 20, offset: const Offset(0, 6), spreadRadius: -2),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onAddClick,
                    child: const SizedBox.square(
                      dimension: 50,
                      child: Icon(Icons.add_rounded, color: AppColors.forest, size: 28),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _tab(2),
          _tab(3),
        ],
      ),
    );
  }
}
