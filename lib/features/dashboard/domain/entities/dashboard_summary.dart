class DailyIncome {
  final String dayName;
  final DateTime date;
  final int totalOmzet;

  DailyIncome({
    required this.dayName,
    required this.date,
    required this.totalOmzet,
  });
}

class RecentActivity {
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final int? amount;
  final bool isIncome;
  final List<String> itemNames;

  RecentActivity({
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.amount,
    this.isIncome = false,
    this.itemNames = const [],
  });
}

class DashboardSummary {
  final String greeting;
  final String currentDate;
  final int totalOmzet;
  final double totalItemsSold;
  final int weeklyNetProfit;
  final List<DailyIncome> dailyIncomes;
  final List<RecentActivity> recentActivities;

  DashboardSummary({
    required this.greeting,
    required this.currentDate,
    required this.totalOmzet,
    required this.totalItemsSold,
    required this.weeklyNetProfit,
    required this.dailyIncomes,
    required this.recentActivities,
  });
}
