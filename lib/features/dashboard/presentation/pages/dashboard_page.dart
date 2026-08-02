import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import 'package:intl/intl.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<DashboardCubit>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await context.read<DashboardCubit>().loadDashboard();
          },
          child: BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, state) {
              if (state is DashboardLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is DashboardError) {
                return Center(child: Text(state.message));
              } else if (state is DashboardLoaded) {
                final data = state.summary;
                return ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // Tampilan Pembuka
                    _buildHeader(data.greeting, data.currentDate),
                    const SizedBox(height: 24),
                    
                    // Tampilan Pertama
                    _buildMetrikUtama(data),
                    const SizedBox(height: 24),

                    // Tampilan Kedua
                    _buildPendapatanHarian(data),
                    const SizedBox(height: 24),

                    // Tampilan Ketiga
                    _buildHistoriAktivitas(data),
                    const SizedBox(height: 80), // padding for FAB
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String greeting, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.text),
        ),
        const SizedBox(height: 4),
        Text(
          date,
          style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
      ],
    );
  }

  Widget _buildMetrikUtama(dynamic data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ringkasan Minggu Ini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetrikCard('Penjualan', CurrencyFormatter.formatRupiah(data.totalOmzet), AppColors.primary, true),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetrikCard('Barang Terjual', '${data.totalItemsSold.toInt()} Pcs', AppColors.secondary, false),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Laba Bersih Minggu Ini', style: TextStyle(color: AppColors.success)),
              const SizedBox(height: 8),
              Text(
                CurrencyFormatter.formatRupiah(data.weeklyNetProfit),
                style: AppTheme.monoTextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetrikCard(String title, String value, Color color, bool isMoney) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            value,
            style: isMoney 
                ? AppTheme.monoTextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)
                : const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPendapatanHarian(dynamic data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Pendapatan per Hari', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: data.dailyIncomes.map<Widget>((day) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(day.dayName, style: const TextStyle(fontWeight: FontWeight.w500)),
                    Text(
                      CurrencyFormatter.formatRupiah(day.totalOmzet),
                      style: AppTheme.monoTextStyle(color: day.totalOmzet > 0 ? AppColors.primary : AppColors.textMuted),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoriAktivitas(dynamic data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Histori Aktivitas Terakhir', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (data.recentActivities.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Belum ada aktivitas', style: TextStyle(color: AppColors.textMuted)),
          )),
        ...data.recentActivities.map<Widget>((activity) {
          final isIncome = activity.isIncome;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            elevation: 0,
            color: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.border.withValues(alpha: 0.5))),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isIncome ? AppColors.success.withValues(alpha: 0.1) : AppColors.secondary.withValues(alpha: 0.1),
                child: Icon(
                  isIncome ? Icons.arrow_downward : Icons.inventory_2,
                  color: isIncome ? AppColors.success : AppColors.secondary,
                  size: 20,
                ),
              ),
              title: Text(activity.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(activity.subtitle, style: const TextStyle(fontSize: 12)),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (activity.amount != null)
                    Text(
                      '+${CurrencyFormatter.formatRupiah(activity.amount!)}',
                      style: AppTheme.monoTextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  Text(
                    DateFormat('HH:mm').format(activity.timestamp),
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}
