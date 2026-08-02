import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../cubit/transaction_cubit.dart';
import '../cubit/transaction_state.dart';

class HistoriTransaksiPage extends StatefulWidget {
  const HistoriTransaksiPage({super.key});

  @override
  State<HistoriTransaksiPage> createState() => _HistoriTransaksiPageState();
}

class _HistoriTransaksiPageState extends State<HistoriTransaksiPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    // Muat data dari jam 00:00 sampai 23:59 pada hari yang dipilih
    final start = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final end = start.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1));
    context.read<TransactionCubit>().loadTransactions(start, end);
  }

  Future<void> _pilihTanggal(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy', 'id_ID').format(_selectedDate);
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Penjualan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () => _pilihTanggal(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            color: AppColors.surface,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tanggal: $dateStr',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => _pilihTanggal(context),
                  child: const Text('Ubah'),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<TransactionCubit, TransactionState>(
              builder: (context, state) {
                if (state is TransactionLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TransactionLoaded) {
                  final transactions = state.transactions;
                  
                  if (transactions.isEmpty) {
                    return const Center(child: Text('Belum ada penjualan di tanggal ini.'));
                  }
                  
                  int totalOmzet = transactions.fold(0, (sum, item) => sum + item.totalAmount);
                  int totalLaba = transactions.fold(0, (sum, item) => sum + item.totalProfit);
                  
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Card(
                                color: AppColors.accent.withValues(alpha: 0.2),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      const Text('Total Omzet', style: TextStyle(color: AppColors.textMuted)),
                                      const SizedBox(height: 8),
                                      Text(
                                        CurrencyFormatter.formatRupiah(totalOmzet),
                                        style: AppTheme.monoTextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Card(
                                color: AppColors.success.withValues(alpha: 0.1),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    children: [
                                      const Text('Laba Bersih', style: TextStyle(color: AppColors.success)),
                                      const SizedBox(height: 8),
                                      Text(
                                        CurrencyFormatter.formatRupiah(totalLaba),
                                        style: AppTheme.monoTextStyle(
                                          fontWeight: FontWeight.bold, 
                                          fontSize: 16,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: transactions.length,
                          itemBuilder: (context, index) {
                            final trx = transactions[index];
                            final timeStr = DateFormat('HH:mm').format(trx.timestamp);
                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ExpansionTile(
                                title: Text('Transaksi $timeStr'),
                                subtitle: Text('Total: ${CurrencyFormatter.formatRupiah(trx.totalAmount)}'),
                                children: trx.items.map((item) {
                                  return ListTile(
                                    title: Text(item.productName ?? '-'),
                                    subtitle: Text(
                                      '${item.quantity} x ${CurrencyFormatter.formatRupiah(item.sellingPrice ?? 0)}',
                                      style: AppTheme.monoTextStyle(fontSize: 14, color: AppColors.textMuted),
                                    ),
                                    trailing: Text(
                                      CurrencyFormatter.formatRupiah(item.subtotalAmount ?? 0),
                                      style: AppTheme.monoTextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                    ),
                                  );
                                }).toList(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
