import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/exchange_rate.dart';
import '../repositories/rate_repository.dart';
import '../utils/app_strings.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../viewmodels/rates_view_model.dart';
import 'widgets/bubble_widgets.dart';
import 'widgets/form_widgets.dart';
import 'widgets/state_views.dart';

/// Layar Kurs & Konverter.
class RatesScreen extends StatelessWidget {
  const RatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RatesViewModel(context.read<RateRepository>()),
      child: Builder(builder: _buildContent),
    );
  }

  Widget _buildContent(BuildContext context) {
    final viewModel = context.watch<RatesViewModel>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              title: AppStrings.titleRates,
              trailing: CircleIconButton(
                icon: Icons.refresh_rounded,
                onPressed: viewModel.loadRates,
                tooltip: AppStrings.ratesRefresh,
              ),
            ),
            Expanded(child: _buildBody(context, viewModel)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RatesViewModel viewModel) {
    final result = viewModel.result;
    if (viewModel.isLoading) return const LoadingView();
    if (viewModel.errorMessage != null || result == null) {
      return ErrorView(message: viewModel.errorMessage ?? AppStrings.errorGeneric, onRetry: viewModel.loadRates);
    }

    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, AppShapes.navClearance),
      children: [
        BubbleCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel(AppStrings.ratesInputLabel),
              AmountTextField(value: viewModel.amountInput, onChanged: viewModel.changeAmount),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.xs, Spacing.md, Spacing.xs, Spacing.sm + Spacing.xs),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: ExtendedColors.of(context).income, shape: BoxShape.circle),
              ),
              const SizedBox(width: Spacing.sm),
              Text(
                AppStrings.ratesLastUpdated(DateFormatter.formatFull(result.date)),
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        for (final rate in result.rates)
          Padding(
            key: ValueKey(rate.currencyCode),
            padding: const EdgeInsets.only(bottom: 10),
            child: _RateCard(rate: rate, convertedAmount: viewModel.convert(rate)),
          ),
      ],
    );
  }
}

/// Satu baris mata uang: bendera, kode, nama, hasil konversi, dan nilai kurs.
class _RateCard extends StatelessWidget {
  const _RateCard({required this.rate, required this.convertedAmount});

  final ExchangeRate rate;
  final double convertedAmount;

  static const _names = {
    'USD': AppStrings.currencyUsd,
    'EUR': AppStrings.currencyEur,
    'SGD': AppStrings.currencySgd,
    'JPY': AppStrings.currencyJpy,
    'MYR': AppStrings.currencyMyr,
    'AUD': AppStrings.currencyAud,
  };

  static const _flags = {'USD': '🇺🇸', 'EUR': '🇪🇺', 'SGD': '🇸🇬', 'JPY': '🇯🇵', 'MYR': '🇲🇾', 'AUD': '🇦🇺'};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = rate.currencyCode;
    final secondary = theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final converted = NumberFormat('#,##0.##', 'id_ID').format(convertedAmount);

    return BubbleItem(
      child: Row(
        children: [
          Text(_flags[code] ?? '💱', style: const TextStyle(fontSize: 26)),
          const SizedBox(width: Spacing.sm + Spacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: theme.textTheme.titleSmall),
                Text(_names[code] ?? code, style: secondary),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$converted $code', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              Text('1 $code ≈ ${CurrencyFormatter.formatRp(rate.rateToIdr.round())}', style: secondary),
            ],
          ),
        ],
      ),
    );
  }
}
