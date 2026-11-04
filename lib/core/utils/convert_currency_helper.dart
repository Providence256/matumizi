class CurrencyConverter {
  static double? convert({
    required double? amount,
    required Map<String, double> rates,
    required String? from,
    required String? to,
  }) {
    if (amount == null || from == null || to == null) return null;
    if (from == to) return amount;

    final fromRate = rates[from];
    final toRate = rates[to];

    if (fromRate == null || toRate == null || fromRate == 0) {
      return null;
    }

    return amount * (toRate / fromRate);
  }
}
