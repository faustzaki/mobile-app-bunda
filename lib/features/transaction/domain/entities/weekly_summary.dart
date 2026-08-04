class DailyBreakdown {
  final String dayName;
  final DateTime date;
  final int totalOmzet;
  final int totalModal;
  final int totalProfit;
  final int txCount;

  DailyBreakdown({
    required this.dayName,
    required this.date,
    required this.totalOmzet,
    required this.totalModal,
    required this.totalProfit,
    required this.txCount,
  });
}

class TopProductSummary {
  final String productName;
  final int quantitySold;
  final int totalOmzet;

  TopProductSummary({
    required this.productName,
    required this.quantitySold,
    required this.totalOmzet,
  });
}

class WeeklySummary {
  final DateTime startOfWeek;
  final DateTime endOfWeek;
  final int totalOmzet;
  final int totalModal;
  final int totalProfit;
  final List<DailyBreakdown> dailyBreakdowns;
  final List<TopProductSummary> topProducts;

  WeeklySummary({
    required this.startOfWeek,
    required this.endOfWeek,
    required this.totalOmzet,
    required this.totalModal,
    required this.totalProfit,
    required this.dailyBreakdowns,
    required this.topProducts,
  });
}
