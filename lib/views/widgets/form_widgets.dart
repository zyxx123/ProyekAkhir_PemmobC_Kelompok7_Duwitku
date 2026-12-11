import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/app_strings.dart';
import '../../utils/formatters.dart';
import '../../models/transaction.dart';
import '../../utils/app_theme.dart';
import 'bubble_widgets.dart';
import 'category_ui.dart';

/// Pilihan Pengeluaran / Pemasukan berbentuk pil (yang terpilih berwarna hijau gelap).
class TypeToggle extends StatelessWidget {
  const TypeToggle({super.key, required this.selected, required this.onSelected});

  final TransactionType selected;
  final ValueChanged<TransactionType> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = ExtendedColors.of(context);
    return Container(
      padding: const EdgeInsets.all(Spacing.xs),
      decoration: ShapeDecoration(
        color: colors.bubbleItem,
        shape: StadiumBorder(side: BorderSide(color: colors.bubbleBorder)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final type in const [TransactionType.expense, TransactionType.income])
            Material(
              color: type == selected ? scheme.primary : Colors.transparent,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelected(type),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Spacing.sm),
                  child: Text(
                    type.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: type == selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Memformat angka menjadi pemisah ribuan saat mengetik: "1500000" -> "1.500.000".
class ThousandsSeparatorFormatter extends TextInputFormatter {
  const ThousandsSeparatorFormatter();

  static const maxDigits = 12;

  /// Ambil digit saja, buang nol di depan, batasi 12 digit.
  static String digitsOf(String text) {
    var digits = text.replaceAll(RegExp(r'[^0-9]'), '').replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);
    return digits;
  }

  static String format(String digits) =>
      digits.isEmpty ? '' : CurrencyFormatter.formatRp(int.parse(digits)).replaceFirst('Rp ', '');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final formatted = format(digitsOf(newValue.text));
    return TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
  }
}

/// Field nominal Rupiah besar. [value] dan [onChanged] berisi digit mentah (tanpa titik).
class AmountTextField extends StatefulWidget {
  const AmountTextField({super.key, required this.value, required this.onChanged, this.errorText});

  final String value;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  State<AmountTextField> createState() => _AmountTextFieldState();
}

class _AmountTextFieldState extends State<AmountTextField> {
  late final TextEditingController _controller =
      TextEditingController(text: ThousandsSeparatorFormatter.format(widget.value));

  @override
  void didUpdateWidget(AmountTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sinkronkan bila nilai diubah dari luar (mis. data edit selesai dimuat)
    if (ThousandsSeparatorFormatter.digitsOf(_controller.text) != widget.value) {
      _controller.text = ThousandsSeparatorFormatter.format(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          inputFormatters: const [ThousandsSeparatorFormatter()],
          onChanged: (text) => widget.onChanged(ThousandsSeparatorFormatter.digitsOf(text)),
          style: theme.textTheme.headlineSmall,
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: Spacing.md, right: Spacing.sm),
              child: Text(
                AppStrings.amountPrefix.trim(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(),
            contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 18),
            errorText: widget.errorText == null ? null : '',
            errorStyle: const TextStyle(height: 0, fontSize: 0),
          ),
        ),
        FieldError(widget.errorText),
      ],
    );
  }
}

/// Pemilih kategori berbentuk field dropdown.
class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
    this.errorText,
  });

  final List<Category> categories;
  final Category? selected;
  final ValueChanged<Category> onSelected;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(AppStrings.formCategoryLabel),
        DropdownButtonFormField<Category>(
          // key memaksa field dibuat ulang saat jenis/kategori berubah dari ViewModel
          key: ValueKey('${categories.first.type}-$selected'),
          initialValue: categories.contains(selected) ? selected : null,
          isExpanded: true,
          borderRadius: BorderRadius.circular(AppShapes.item),
          dropdownColor: theme.colorScheme.surfaceContainerLowest,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: theme.colorScheme.onSurfaceVariant),
          hint: const Text(AppStrings.formCategoryPlaceholder),
          style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurface),
          decoration: InputDecoration(
            errorText: errorText == null ? null : '',
            errorStyle: const TextStyle(height: 0, fontSize: 0),
          ),
          items: [
            for (final category in categories)
              DropdownMenuItem(
                value: category,
                child: Row(
                  children: [
                    CategoryIcon(category: category, size: 28),
                    const SizedBox(width: Spacing.sm + Spacing.xs),
                    Text(category.label),
                  ],
                ),
              ),
          ],
          onChanged: (category) {
            if (category != null) onSelected(category);
          },
        ),
        FieldError(errorText),
      ],
    );
  }
}

/// Field tanggal read-only yang membuka dialog pemilih tanggal.
class DatePickerField extends StatelessWidget {
  const DatePickerField({
    super.key,
    required this.date,
    required this.lastDate,
    required this.onDateSelected,
    this.errorText,
  });

  final DateTime date;
  final DateTime lastDate; // hari ini: tanggal masa depan tidak bisa dipilih
  final ValueChanged<DateTime> onDateSelected;
  final String? errorText;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date.isAfter(lastDate) ? lastDate : date,
      firstDate: DateTime(2000),
      lastDate: lastDate,
      confirmText: AppStrings.actionDone,
      cancelText: AppStrings.dialogCancel,
    );
    if (picked != null) onDateSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel(AppStrings.formDateCardLabel),
        InkWell(
          onTap: () => _pickDate(context),
          borderRadius: BorderRadius.circular(AppShapes.field),
          child: InputDecorator(
            decoration: InputDecoration(
              suffixIcon: Icon(Icons.calendar_today_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
              errorText: errorText == null ? null : '',
              errorStyle: const TextStyle(height: 0, fontSize: 0),
            ),
            child: Text(DateFormatter.formatFull(date), style: theme.textTheme.titleSmall),
          ),
        ),
        FieldError(errorText),
      ],
    );
  }
}
