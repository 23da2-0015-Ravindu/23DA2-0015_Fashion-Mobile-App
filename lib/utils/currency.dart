import 'package:intl/intl.dart';

final _lkrFormat = NumberFormat('#,##0.00', 'en_US');

String formatLkr(num value) {
  return 'Rs. ${_lkrFormat.format(value)}';
}
