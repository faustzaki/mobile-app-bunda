import 'package:isar_community/isar.dart';
import '../../../../core/database/models/transaction.dart';
import '../../../../core/database/models/stock_log.dart';
import '../../../../core/database/models/user_profile.dart';
import '../../domain/entities/dashboard_summary.dart';

abstract class DashboardLocalDataSource {
  Future<DashboardSummary> getSummary();
}

class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  final Isar isar;

  DashboardLocalDataSourceImpl(this.isar);

  @override
  Future<DashboardSummary> getSummary() async {
    final now = DateTime.now();
    // Start of current week (Monday)
    final int currentWeekday = now.weekday; // 1 = Monday, 7 = Sunday
    final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: currentWeekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 7)).subtract(const Duration(milliseconds: 1));

    // Get transactions for this week
    final weeklyTransactions = await isar.transactions
        .filter()
        .timestampBetween(startOfWeek, endOfWeek)
        .sortByTimestampDesc()
        .findAll();

    int totalOmzet = 0;
    int weeklyNetProfit = 0;
    double totalItemsSold = 0;

    // Daily incomes init
    final Map<int, DailyIncome> dailyMap = {};
    for (int i = 0; i < 7; i++) {
      final d = startOfWeek.add(Duration(days: i));
      dailyMap[i + 1] = DailyIncome(
        dayName: _getDayName(i + 1),
        date: d,
        totalOmzet: 0,
      );
    }

    for (var tx in weeklyTransactions) {
      totalOmzet += tx.totalAmount;
      weeklyNetProfit += tx.totalProfit;
      
      for (var item in tx.items) {
        totalItemsSold += (item.quantity ?? 0);
      }

      final wd = tx.timestamp.weekday;
      if (dailyMap.containsKey(wd)) {
        dailyMap[wd] = DailyIncome(
          dayName: dailyMap[wd]!.dayName,
          date: dailyMap[wd]!.date,
          totalOmzet: dailyMap[wd]!.totalOmzet + tx.totalAmount,
        );
      }
    }

    // Get recent activities (last 5 from transactions and stock logs combined)
    final recentTxs = await isar.transactions.where().sortByTimestampDesc().limit(15).findAll();
    final recentStocks = await isar.stockLogs.where().sortByTimestampDesc().limit(15).findAll();

    final List<RecentActivity> activities = [];
    for (var tx in recentTxs) {
      activities.add(RecentActivity(
        title: 'Penjualan',
        subtitle: '${tx.items.length} Barang',
        timestamp: tx.timestamp,
        amount: tx.totalAmount,
        isIncome: true,
        itemNames: tx.items.map((e) => e.productName ?? 'Produk Tidak Dikenal').toList(),
      ));
    }
    
    for (var sl in recentStocks) {
      if (sl.type == StockLogType.sale) continue;
      
      await sl.product.load(); // Load product link to get the name

      String title = 'Mutasi Stok';
      if (sl.type == StockLogType.stockIn) {
        title = 'Stok Masuk';
      } else if (sl.type == StockLogType.stockOut && (sl.notes == 'Stok Habis' || sl.notes == 'Stok Habis Terjual')) {
        title = 'Stok Habis Terjual';
      }

      String subtitle = sl.notes ?? 'Update stok';
      if (sl.type == StockLogType.stockIn && sl.notes == 'Stok Masuk (Kalkulator Porsi)') {
        subtitle = 'Via Kalkulator Porsi';
      }

      activities.add(RecentActivity(
        title: title,
        subtitle: subtitle,
        timestamp: sl.timestamp,
        amount: null,
        isIncome: false,
        itemNames: sl.product.value?.name != null ? [sl.product.value!.name] : [],
      ));
    }

    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final topActivities = activities.take(5).toList();

    // Get user profile for greeting
    final profile = await isar.userProfiles.get(1);
    final ownerName = profile?.ownerName ?? 'Bunda';

    return DashboardSummary(
      greeting: _getGreeting(now, ownerName),
      currentDate: _formatDate(now),
      totalOmzet: totalOmzet,
      totalItemsSold: totalItemsSold,
      weeklyNetProfit: weeklyNetProfit,
      dailyIncomes: dailyMap.values.toList(),
      recentActivities: topActivities,
    );
  }

  String _getDayName(int weekday) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return days[weekday - 1];
  }

  String _getGreeting(DateTime time, String ownerName) {
    final hour = time.hour;
    if (hour < 11) return 'Pagi $ownerName';
    if (hour < 15) return 'Siang $ownerName';
    if (hour < 18) return 'Sore $ownerName';
    return 'Malam $ownerName';
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${_getDayName(date.weekday)}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
