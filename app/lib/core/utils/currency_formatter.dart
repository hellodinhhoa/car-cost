import 'package:intl/intl.dart';

final _vndFormat = NumberFormat.currency(
  locale: 'vi_VN',
  symbol: '₫',
  decimalDigits: 0,
);

String formatVnd(int amount) => _vndFormat.format(amount);

String formatVndDouble(double amount) => _vndFormat.format(amount.round());

String formatNumber(int value) => NumberFormat('#,###', 'vi_VN').format(value);
