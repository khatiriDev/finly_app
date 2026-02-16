import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

class NumberSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String cleanedText = newValue.text.replaceAll(RegExp(r'[^\d۰-۹]'), '');

    if (cleanedText.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final String englishNumber = cleanedText.toEnglishDigit();

    final formatter = NumberFormat('#,###');

    final num number = int.tryParse(englishNumber) ?? 0;

    final String formattedEnglishText = formatter.format(number);

    final String newText = formattedEnglishText.toPersianDigit();

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

class PersianDigitInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final newText = newValue.text.toPersianDigit();
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
