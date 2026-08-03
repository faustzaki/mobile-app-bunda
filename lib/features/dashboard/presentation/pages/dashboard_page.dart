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
          final isStokHabis = activity.title == 'Stok Habis Terjual';
          
          Color avatarBgColor = isIncome ? AppColors.success.withValues(alpha: 0.1) : AppColors.secondary.withValues(alpha: 0.1);
          Color iconColor = isIncome ? AppColors.success : AppColors.secondary;
          IconData iconData = isIncome ? Icons.arrow_downward : Icons.inventory_2;
          
          if (isStokHabis) {
            avatarBgColor = AppColors.success.withValues(alpha: 0.1);
            iconColor = AppColors.success;
            iconData = Icons.monetization_on;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            elevation: 0,
            color: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.border.withValues(alpha: 0.5))),
            child: ListTile(
              onTap: () => _showActivityDetailBottomSheet(context, activity),
              leading: CircleAvatar(
                backgroundColor: avatarBgColor,
                child: Icon(
                  iconData,
                  color: iconColor,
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

  void _showActivityDetailBottomSheet(BuildContext context, dynamic activity) {
    if (activity.itemNames.isEmpty) return;
    
    final isIncome = activity.isIncome;
    final isStokHabis = activity.title == 'Stok Habis Terjual';
    
    Color iconColor = isIncome ? AppColors.success : AppColors.secondary;
    IconData iconData = isIncome ? Icons.arrow_downward : Icons.inventory_2;
    
    if (isStokHabis) {
      iconColor = AppColors.success;
      iconData = Icons.monetization_on;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: AppColors.background,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Detail ${activity.title}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      DateFormat('HH:mm').format(activity.timestamp),
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: AppColors.border),
                const SizedBox(height: 16),
                ...activity.itemNames.map<Widget>((name) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: iconColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            iconData,
                            color: iconColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(fontSize: 16, color: AppColors.text),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
