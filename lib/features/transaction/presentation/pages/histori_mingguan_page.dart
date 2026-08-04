import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../cubit/weekly_report_cubit.dart';
import '../cubit/weekly_report_state.dart';
import 'histori_transaksi_page.dart';

class HistoriMingguanPage extends StatefulWidget {
  const HistoriMingguanPage({super.key});

  @override
  State<HistoriMingguanPage> createState() => _HistoriMingguanPageState();
}

class _HistoriMingguanPageState extends State<HistoriMingguanPage> {
  @override
  void initState() {
    super.initState();
    context.read<WeeklyReportCubit>().currentWeek();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Laporan & Histori Mingguan'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: BlocBuilder<WeeklyReportCubit, WeeklyReportState>(
        builder: (context, state) {
          if (state is WeeklyReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is WeeklyReportError) {
            return Center(child: Text(state.message));
          }
          if (state is WeeklyReportLoaded) {
            final summary = state.summary;
            final DateFormat formatter = DateFormat('dd MMM yyyy', 'id_ID');
            final dateRangeStr = '${formatter.format(summary.startOfWeek)} - ${formatter.format(summary.endOfWeek)}';

            return ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Navigasi Minggu
                _buildWeekNavigator(context, dateRangeStr),
                const SizedBox(height: 24),
                
                // Ringkasan 3 Metrik
                _buildSummaryCards(summary.totalOmzet, summary.totalModal, summary.totalProfit),
                const SizedBox(height: 24),
                
                // Breakdown 7 Hari
                const Text(
                  'Breakdown Harian',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.text),
                ),
                const SizedBox(height: 12),
                ...summary.dailyBreakdowns.map((day) => _buildDailyCard(context, day)),
                const SizedBox(height: 24),

                // Top 3 Produk Terlaris
                const Text(
                  'Top 3 Produk Terlaris',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.text),
                ),
                const SizedBox(height: 12),
                if (summary.topProducts.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(16), child: Text('Belum ada data barang terjual minggu ini.')))
                else
                  ...summary.topProducts.asMap().entries.map((e) => _buildTopProductCard(e.key, e.value)),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildWeekNavigator(BuildContext context, String dateRangeStr) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: AppColors.primary),
            onPressed: () => context.read<WeeklyReportCubit>().previousWeek(),
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Rentang Minggu Ini',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 4),
                Text(
                  dateRangeStr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.text),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: AppColors.primary),
            onPressed: () => context.read<WeeklyReportCubit>().nextWeek(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(int omzet, int modal, int profit) {
    return Column(
      children: [
        _buildMetricCard(
          title: 'Laba Bersih Mingguan',
          amount: profit,
          color: AppColors.success,
          icon: Icons.trending_up,
          isPrimary: true,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Total Omzet',
                amount: omzet,
                color: AppColors.primary,
                icon: Icons.account_balance_wallet,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Beli Modal',
                amount: modal,
                color: AppColors.warning,
                icon: Icons.shopping_cart,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required int amount,
    required Color color,
    required IconData icon,
    bool isPrimary = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isPrimary ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(fontSize: isPrimary ? 14 : 12, color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.formatRupiah(amount),
            style: AppTheme.monoTextStyle(
              fontSize: isPrimary ? 24 : 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyCard(BuildContext context, dynamic day) {
    final DateFormat formatter = DateFormat('dd MMM');
    final dateStr = formatter.format(day.date);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => HistoriTransaksiPage(initialDate: day.date),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Text(
                        day.dayName,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.text, fontSize: 13),
                      ),
                      Text(
                        dateStr,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 1,
                  height: 30,
                  color: AppColors.border,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Omzet: ${CurrencyFormatter.formatRupiah(day.totalOmzet)}',
                        style: AppTheme.monoTextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                      Text(
                        'Laba: ${CurrencyFormatter.formatRupiah(day.totalProfit)}',
                        style: AppTheme.monoTextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.success),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${day.txCount} Trx',
                    style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: AppColors.border, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopProductCard(int index, dynamic product) {
    final List<String> medals = ['🥇', '🥈', '🥉'];
    final medal = index < medals.length ? medals[index] : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Text(medal, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  'Terjual: ${product.quantitySold} pcs',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.formatRupiah(product.totalOmzet),
            style: AppTheme.monoTextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
