import 'package:flutter/material.dart';

import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import 'bubble_widgets.dart';

/// Indikator loading di tengah layar.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

/// Tampilan kosong dalam "bubble card": ikon + teks.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BubbleCard(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.xl),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            IconBadge(icon: Icons.receipt_long_rounded, color: theme.colorScheme.primary, size: 56),
            const SizedBox(height: Spacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tampilan error: ikon + pesan + tombol "Coba lagi".
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: BubbleCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconBadge(icon: Icons.wifi_off_rounded, color: theme.colorScheme.error, size: 56),
              const SizedBox(height: Spacing.md),
              Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
              const SizedBox(height: Spacing.lg),
              LimeButton(label: AppStrings.actionRetry, icon: Icons.refresh_rounded, onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog konfirmasi hapus. Mengembalikan true bila pengguna menekan "Hapus".
Future<bool> showConfirmDeleteDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return AlertDialog(
        // Center agar kotak ikon tidak melebar mengikuti lebar dialog
        icon: Center(child: IconBadge(icon: Icons.delete_outline_rounded, color: theme.colorScheme.error, size: 52)),
        title: Text(AppStrings.dialogDeleteTitle, style: theme.textTheme.titleLarge),
        content: Text(
          AppStrings.dialogDeleteMessage,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(AppStrings.dialogCancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            child: const Text(AppStrings.dialogDeleteConfirm),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
