//lib/core/widgets/cards/transaction_input_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../data/models/transaction_category.dart';
import '../../../data/models/transaction_entry_draft.dart';
import '../../theme/app_colors.dart';

class TransactionInputCard extends StatelessWidget {
  final int index;
  final TransactionEntryDraft entry;
  final TransactionType type;
  final bool canDelete;
  final VoidCallback? onDelete;
  final VoidCallback onChanged;

  const TransactionInputCard({
    super.key,
    required this.index,
    required this.entry,
    required this.type,
    this.canDelete = false,
    this.onDelete,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.brownPrimary : AppColors.creamSurface;
    final labelColor = isDark ? Colors.white : AppColors.brownPrimary;
    final fieldBg = isDark ? AppColors.brownDarkBase : Colors.white;
    final borderColor = isDark ? AppColors.creamSurface : AppColors.brownPrimary;
    final hintColor = labelColor.withValues(alpha: 0.45);

    final isExpense = type == TransactionType.expense;
    final nameHint = isExpense
        ? 'Masukan nama barang/jasa/tagihan'
        : 'Masukan nama pemasukan';
    final amountHint = isExpense
        ? 'Masukan harga barang/jasa/tagihan'
        : 'Masukan nominal jumlah pemasukan';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nama',
                style: TextStyle(
                  color: labelColor,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (canDelete)
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(
                    Icons.close_rounded,
                    size: 19,
                    color: labelColor.withValues(alpha: 0.75),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          _buildInputField(
            controller: entry.nameController,
            focusNode: entry.nameFocus,
            hintText: nameHint,
            errorText: entry.nameError,
            fieldBg: fieldBg,
            textColor: labelColor,
            hintColor: hintColor,
            normalBorderColor: borderColor,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => entry.amountFocus.requestFocus(),
            onChanged: (_) {
              if (entry.nameError != null) entry.nameError = null;
              onChanged();
            },
          ),
          const SizedBox(height: 14),
          Text(
            'Nominal',
            style: TextStyle(
              color: labelColor,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          _buildInputField(
            controller: entry.amountController,
            focusNode: entry.amountFocus,
            hintText: amountHint,
            errorText: entry.amountError,
            fieldBg: fieldBg,
            textColor: labelColor,
            hintColor: hintColor,
            normalBorderColor: borderColor,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              _ThousandsSeparatorFormatter(),
            ],
            onChanged: (_) {
              if (entry.amountError != null) entry.amountError = null;
              onChanged();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required String? errorText,
    required Color fieldBg,
    required Color textColor,
    required Color hintColor,
    required Color normalBorderColor,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onSubmitted,
    required ValueChanged<String> onChanged,
  }) {
    final hasError = errorText != null;
    final activeBorder = hasError ? const Color(0xFFD93025) : normalBorderColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          onSubmitted: onSubmitted,
          onChanged: onChanged,
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: hintColor,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: fieldBg,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: activeBorder,
                width: hasError ? 1.5 : 1.1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: activeBorder,
                width: 1.7,
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.error_outline,
                size: 13,
                color: Color(0xFFD93025),
              ),
              const SizedBox(width: 4),
              Text(
                errorText,
                style: const TextStyle(
                  color: Color(0xFFD93025),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ThousandsSeparatorFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }
    final number = int.tryParse(newValue.text.replaceAll('.', ''));
    if (number == null) return oldValue;

    final formatted = _formatter.format(number);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}