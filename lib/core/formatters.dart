import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _currencyFormat = NumberFormat('#,##0', 'fr_FR');
  static final DateFormat _dayFormat = DateFormat('EEEE d MMMM yyyy', 'fr_FR');
  static final DateFormat _shortDayFormat = DateFormat('EEE d MMM', 'fr_FR');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy', 'fr_FR');

  static String formatAmount(double amount, {String currency = 'FCFA'}) {
    final formatted = _currencyFormat.format(amount);
    return '$formatted $currency';
  }

  static String formatAmountShort(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}k';
    }
    return amount.toStringAsFixed(0);
  }

  static String formatDate(DateTime date) {
    return _dayFormat.format(date);
  }

  static String formatShortDate(DateTime date) {
    return _shortDayFormat.format(date);
  }

  static String formatMonthYear(DateTime date) {
    return _monthYearFormat.format(date);
  }

  static String formatMonthShort(DateTime date) {
    return DateFormat.MMM('fr_FR').format(date).toUpperCase();
  }

  static String formatGroupDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return "Aujourd'hui";
    } else if (dateOnly == yesterday) {
      return 'Hier';
    } else {
      return DateFormat('d MMMM yyyy', 'fr_FR').format(date);
    }
  }

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final diff = today.difference(dateOnly).inDays;

    if (diff < 0) return 'À venir';
    if (diff == 0) return "Aujourd'hui";
    if (diff == 1) return 'Hier';
    if (diff < 7) return 'Il y a $diff jours';
    return DateFormat('d MMM', 'fr_FR').format(date);
  }
}
