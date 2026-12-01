import 'package:intl/intl.dart';

final NumberFormat _currencyFormat =
    NumberFormat.currency(symbol: '\$', decimalDigits: 2);
final DateFormat _databaseDateFormat = DateFormat('yyyy-MM-dd');
final DateFormat _displayDateFormat = DateFormat('EEE, MMM d, yyyy');
final DateFormat _shortDateFormat = DateFormat('MMM d, yyyy');

/// Formats a cost like `$12.99`.
String formatCurrency(double amount) => _currencyFormat.format(amount);

/// Converts a date to the `yyyy-MM-dd` text stored in the database.
/// This format sorts correctly as text, so ORDER BY works on it.
String toDatabaseDate(DateTime date) => _databaseDateFormat.format(date);

/// Parses a `yyyy-MM-dd` value read from the database.
DateTime fromDatabaseDate(String value) => _databaseDateFormat.parse(value);

/// Long date for headings, e.g. `Mon, Nov 30, 2026`.
String formatDisplayDate(DateTime date) => _displayDateFormat.format(date);

/// Short date for buttons, e.g. `Nov 30, 2026`.
String formatShortDate(DateTime date) => _shortDateFormat.format(date);
