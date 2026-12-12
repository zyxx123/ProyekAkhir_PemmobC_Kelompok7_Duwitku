import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../viewmodels/home_view_model.dart';
import 'widgets/bubble_widgets.dart';
import 'widgets/state_views.dart';
import 'widgets/transaction_widgets.dart';

/// Layar Beranda.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onAddTransaction,
    required this.onSeeAll,
    required this.onTransactionTap,
  });

  final ValueChanged<TransactionType> onAddTransaction;
  final VoidCallback onSeeAll;
  final ValueChanged<int> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    // 1. Buat ViewModel untuk layar ini
    return ChangeNotifierProvider(
      create: (context) => HomeViewModel(context.read<TransactionRepository>()),
      child: Builder(builder: _buildContent),
    );
  }

  Widget _buildContent(BuildContext context) {
    // 2. watch = gambar ulang otomatis setiap ViewModel memanggil notifyListeners()
    final viewModel = context.watch<HomeViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        // ikon status bar terang di atas header gelap
        value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppShapes.navClearance),
          children: [
            _HomeHeader(viewModel: viewModel, onAddTransaction: onAddTransaction),
            // Lembar melengkung yang menutupi bagian bawah header
            Transform.translate(
              offset: const Offset(0, -Spacing.lg),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(AppShapes.sheet)),
                ),
                padding: const EdgeInsets.fromLTRB(Spacing.md, 28, Spacing.md, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: Spacing.xs, bottom: Spacing.sm + Spacing.xs),
                      child: Text(AppStrings.homeMonthCashflow, style: theme.textTheme.titleMedium),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CashflowCard(
                            label: AppStrings.homeIncomeThisMonth,
                            amount: viewModel.monthIncome,
                            isIncome: true,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: CashflowCard(
                            label: AppStrings.homeExpenseThisMonth,
                            amount: viewModel.monthExpense,
                            isIncome: false,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: Spacing.xs),
                          child: Text(AppStrings.homeRecentTransactions, style: theme.textTheme.titleMedium),
                        ),
                        TextButton(
                          onPressed: onSeeAll,
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [Text(AppStrings.homeSeeAll), Icon(Icons.chevron_right_rounded, size: 18)],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.xs),
                    if (viewModel.recentTransactions.isEmpty)
                      const EmptyView(message: AppStrings.emptyNoTransactions)
                    else
                      for (final transaction in viewModel.recentTransactions)
                        Padding(
                          key: ValueKey(transaction.id),
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TransactionItem(
                            transaction: transaction,
                            onTap: () => onTransactionTap(transaction.id),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header hijau gelap: sapaan, saldo, dan tombol tambah Pemasukan / Pengeluaran.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.viewModel, required this.onAddTransaction});

  final HomeViewModel viewModel;
  final ValueChanged<TransactionType> onAddTransaction;

  @override
  Widget build(BuildContext context) {
    const white70 = Color(0xB3FFFFFF);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.forestLight, AppColors.forest, AppColors.forestDeep],
        ),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // Cahaya dekoratif lembut
          const Positioned(top: -64, right: -64, child: _Glow(size: 224, color: AppColors.lime, opacity: 0.15)),
          const Positioned(top: 96, left: -48, child: _Glow(size: 176, color: AppColors.emerald, opacity: 0.10)),
          Padding(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + Spacing.lg, 20, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GlassPill(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppShapes.iconBox),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: const SizedBox.square(
                        dimension: 40,
                        child: Icon(Icons.account_balance_wallet_rounded, color: AppColors.lime, size: 22),
                      ),
                    ),
                    const SizedBox(width: Spacing.sm + Spacing.xs),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppStrings.titleHomeGreeting, style: TextStyle(color: Color(0x99FFFFFF), fontSize: 12)),
                        Text(
                          AppStrings.appName,
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      AppStrings.homeBalanceLabel,
                      style: TextStyle(color: white70, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    GlassPill(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Spacing.xs),
                      child: Text(
                        DateFormatter.formatMonthYear(viewModel.month),
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Spacing.sm),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.formatRp(viewModel.balance),
                    style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.8),
                  ),
                ),
                const SizedBox(height: Spacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: GlassPill(
                        onTap: () => onAddTransaction(TransactionType.income),
                        child: const SizedBox(
                          height: 52,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.south_west_rounded, color: AppColors.lime, size: 18),
                              SizedBox(width: Spacing.sm),
                              Text(
                                AppStrings.homeAddIncome,
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: Spacing.sm + Spacing.xs),
                    Expanded(
                      child: LimeButton(
                        label: AppStrings.homeAddExpense,
                        icon: Icons.north_east_rounded,
                        onPressed: () => onAddTransaction(TransactionType.expense),
                      ),
                    ),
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

/// Lingkaran bercahaya buram sebagai hiasan latar header.
class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color, required this.opacity});

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color.withValues(alpha: opacity), color.withValues(alpha: 0)]),
      ),
    );
  }
}
