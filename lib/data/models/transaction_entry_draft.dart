//lib/data/models/transaction_entry_draft.dart
import 'package:flutter/material.dart';

class TransactionEntryDraft {
  final String id;
  final TextEditingController nameController;
  final TextEditingController amountController;
  final FocusNode nameFocus;
  final FocusNode amountFocus;
  String? nameError;
  String? amountError;

  TransactionEntryDraft({required this.id})
      : nameController = TextEditingController(),
        amountController = TextEditingController(),
        nameFocus = FocusNode(),
        amountFocus = FocusNode();

  double get parsedAmount {
    final digitsOnly = amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return double.tryParse(digitsOnly) ?? 0;
  }

  bool validate() {
    bool isValid = true;

    if (nameController.text.trim().isEmpty) {
      nameError = 'Nama wajib diisi';
      isValid = false;
    } else {
      nameError = null;
    }

    if (parsedAmount <= 0) {
      amountError = 'Nominal wajib diisi';
      isValid = false;
    } else {
      amountError = null;
    }

    return isValid;
  }

  void dispose() {
    nameController.dispose();
    amountController.dispose();
    nameFocus.dispose();
    amountFocus.dispose();
  }
}