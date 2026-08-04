import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/weekly_summary.dart';
import '../../domain/usecases/get_transactions.dart';
import 'weekly_report_state.dart';

class WeeklyReportCubit extends Cubit<WeeklyReportState> {
  final GetTransactions getTransactionsUseCase;
  DateTime _currentWeekStart = DateTime.now();

  WeeklyReportCubit({required this.getTransactionsUseCase})
      : super(WeeklyReportInitial());

  void loadWeeklyReport([DateTime? dateInWeek]) async {
    try {
      emit(WeeklyReportLoading());

      final targetDate = dateInWeek ?? DateTime.now();
      
      // Calculate Monday of the target date's week
      final int currentWeekday = targetDate.weekday; // 1 = Monday, 7 = Sunday
      final startOfWeek = DateTime(targetDate.year, targetDate.month, targetDate.day)
          .subtract(Duration(days: currentWeekday - 1));
      final endOfWeek = startOfWeek
          .add(const Duration(days: 7))
          .subtract(const Duration(milliseconds: 1));

      _currentWeekStart = startOfWeek;

      final transactions = await getTransactionsUseCase(startOfWeek, endOfWeek);

      int weeklyTotalOmzet = 0;
      int weeklyTotalModal = 0;
      int weeklyTotalProfit = 0;

      // Initialize daily breakdown map
      final Map<int, DailyBreakdown> dailyMap = {};
      for (int i = 0; i < 7; i++) {
        final d = startOfWeek.add(Duration(days: i));
        dailyMap[i + 1] = DailyBreakdown(
          dayName: _getDayName(i + 1),
          date: d,
          totalOmzet: 0,
          totalModal: 0,
          totalProfit: 0,
          txCount: 0,
        );
      }

      // Track products for Top 3
      final Map<String, _ProductStats> productStats = {};

      for (var tx in transactions) {
        weeklyTotalOmzet += tx.totalAmount;
        weeklyTotalProfit += tx.totalProfit;
        
        int txModal = 0;

        for (var item in tx.items) {
          final qty = item.quantity?.toInt() ?? 0;
          final modal = (item.purchasePrice ?? 0) * qty;
          txModal += modal;

          final name = item.productName ?? 'Produk Tidak Dikenal';
          final omzet = (item.sellingPrice ?? 0) * qty;
          
          if (!productStats.containsKey(name)) {
            productStats[name] = _ProductStats(name: name, quantity: 0, omzet: 0);
          }
          productStats[name]!.quantity += qty;
          productStats[name]!.omzet += omzet;
        }

        weeklyTotalModal += txModal;

        final wd = tx.timestamp.weekday;
        if (dailyMap.containsKey(wd)) {
          final current = dailyMap[wd]!;
          dailyMap[wd] = DailyBreakdown(
            dayName: current.dayName,
            date: current.date,
            totalOmzet: current.totalOmzet + tx.totalAmount,
            totalModal: current.totalModal + txModal,
            totalProfit: current.totalProfit + tx.totalProfit,
            txCount: current.txCount + 1,
          );
        }
      }

      // Calculate Top 3 products
      final sortedProducts = productStats.values.toList()
        ..sort((a, b) => b.quantity.compareTo(a.quantity)); // Sort by quantity descending
      
      final topProducts = sortedProducts.take(3).map((p) => TopProductSummary(
        productName: p.name,
        quantitySold: p.quantity,
        totalOmzet: p.omzet,
      )).toList();

      final summary = WeeklySummary(
        startOfWeek: startOfWeek,
        endOfWeek: endOfWeek,
        totalOmzet: weeklyTotalOmzet,
        totalModal: weeklyTotalModal,
        totalProfit: weeklyTotalProfit,
        dailyBreakdowns: dailyMap.values.toList(),
        topProducts: topProducts,
      );

      emit(WeeklyReportLoaded(summary));
    } catch (e) {
      emit(WeeklyReportError('Gagal memuat histori mingguan: ${e.toString()}'));
    }
  }

  void previousWeek() {
    final prev = _currentWeekStart.subtract(const Duration(days: 7));
    loadWeeklyReport(prev);
  }

  void nextWeek() {
    final next = _currentWeekStart.add(const Duration(days: 7));
    loadWeeklyReport(next);
  }

  void currentWeek() {
    loadWeeklyReport(DateTime.now());
  }

  String _getDayName(int weekday) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    return days[weekday - 1];
  }
}

class _ProductStats {
  final String name;
  int quantity;
  int omzet;

  _ProductStats({required this.name, required this.quantity, required this.omzet});
}
