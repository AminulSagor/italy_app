import 'package:intl/intl.dart';

String? localizedCourseOfferPrice({
  required double storeRegularPrice,
  required String quotedRegularPrice,
  required String quotedDiscountPrice,
  required String currencyCode,
}) {
  final double? regular = _priceAmount(quotedRegularPrice);
  final double? discounted = _priceAmount(quotedDiscountPrice);
  if (storeRegularPrice <= 0 ||
      currencyCode.isEmpty ||
      regular == null ||
      regular <= 0 ||
      discounted == null ||
      discounted > regular) {
    return null;
  }
  return NumberFormat.simpleCurrency(
    name: currencyCode,
  ).format(storeRegularPrice * discounted / regular);
}

double? _priceAmount(String value) {
  final String normalized = value.replaceAll(RegExp(r'[^0-9,.]'), '');
  if (normalized.isEmpty) return null;
  final int comma = normalized.lastIndexOf(',');
  final int dot = normalized.lastIndexOf('.');
  final String canonical = comma > dot
      ? normalized.replaceAll('.', '').replaceAll(',', '.')
      : normalized.replaceAll(',', '');
  return double.tryParse(canonical);
}
