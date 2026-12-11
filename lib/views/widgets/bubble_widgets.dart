import 'package:flutter/material.dart';

import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';

/// Kartu besar membulat (32) dengan bayangan lembut — "bubble card".
class BubbleCard extends StatelessWidget {
  const BubbleCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Spacing.lg),
    this.radius = AppShapes.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = ExtendedColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.bubbleCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: colors.bubbleBorder),
        boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 36, offset: const Offset(0, 12), spreadRadius: -4)],
      ),
      child: child,
    );
  }
}

/// Baris membulat (22) berlatar lembut, bisa ditekan — "bubble item".
class BubbleItem extends StatelessWidget {
  const BubbleItem({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(Spacing.md),
    this.radius = AppShapes.item,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = ExtendedColors.of(context);
    final shape = BorderRadius.circular(radius);
    return Material(
      color: colors.bubbleItem,
      shape: RoundedRectangleBorder(
        borderRadius: shape,
        side: BorderSide(color: colors.bubbleBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppShapes.minTouchTarget),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Kotak ikon berwarna transparan (mis. hijau untuk pemasukan, merah untuk pengeluaran).
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.color, this.size = AppShapes.iconCircle});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(size * 0.4)),
      child: Icon(icon, color: color, size: size * 0.45),
    );
  }
}

/// Tombol pil hijau lime bergradasi dengan cahaya (aksi utama).
class LimeButton extends StatelessWidget {
  const LimeButton({super.key, required this.label, required this.onPressed, this.icon, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return Opacity(
      opacity: enabled || isLoading ? 1 : 0.5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.lime, AppColors.limeLight]),
          borderRadius: BorderRadius.circular(AppShapes.minTouchTarget),
          boxShadow: [
            BoxShadow(
              color: AppColors.lime.withValues(alpha: 0.45),
              blurRadius: 20,
              offset: const Offset(0, 6),
              spreadRadius: -2,
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            customBorder: const StadiumBorder(),
            child: SizedBox(
              height: 52,
              child: Center(
                child: isLoading
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.forest),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, size: 18, color: AppColors.forest),
                            const SizedBox(width: Spacing.sm),
                          ],
                          Text(
                            label,
                            style: const TextStyle(color: AppColors.forest, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pil kaca transparan untuk dipakai di atas latar hijau gelap.
class GlassPill extends StatelessWidget {
  const GlassPill({super.key, required this.child, this.onTap, this.padding, this.shape = const StadiumBorder()});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final ShapeBorder shape;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: shape is StadiumBorder
          ? StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.25)))
          : shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );
  }
}

/// Tombol ikon bulat 40px bergaya kaca (mis. tombol kembali, muat ulang).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({super.key, required this.icon, required this.onPressed, required this.tooltip});

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = ExtendedColors.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.bubbleItem,
        shape: CircleBorder(side: BorderSide(color: colors.bubbleBorder)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppShapes.minTouchTarget,
            child: Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

/// Header layar: (opsional) tombol kembali + judul 20 tebal + aksi di kanan.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, this.title, this.onBack, this.trailing});

  final String? title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.sm),
      child: Row(
        children: [
          if (onBack != null) ...[
            CircleIconButton(icon: Icons.arrow_back_rounded, onPressed: onBack!, tooltip: AppStrings.navigateBack),
            const SizedBox(width: Spacing.md),
          ],
          if (title != null)
            Expanded(child: Text(title!, style: Theme.of(context).textTheme.titleLarge))
          else
            const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

/// Label kecil huruf kapital di atas field (mis. "NOMINAL TRANSAKSI").
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, letterSpacing: 0.8),
      ),
    );
  }
}

/// Teks error kecil merah di bawah field.
class FieldError extends StatelessWidget {
  const FieldError(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.xs, left: Spacing.xs),
      child: Text(text!, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.error)),
    );
  }
}

/// Chip filter berbentuk pil: terisi hijau gelap (atau lime saat mode gelap) bila terpilih.
class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = ExtendedColors.of(context);
    final foreground = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Material(
      color: selected ? scheme.primary : colors.bubbleItem,
      shape: StadiumBorder(side: BorderSide(color: selected ? scheme.primary : colors.bubbleBorder)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: foreground), const SizedBox(width: 6)],
              Text(
                label,
                style: TextStyle(color: foreground, fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
