import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/database/models/product.dart';
import '../cubit/stock_cubit.dart';
import '../cubit/stock_state.dart';
import 'produk_form_page.dart';
import 'stok_update_form_page.dart';
import 'kalkulator_porsi_page.dart';
import '../../../transaction/presentation/cubit/transaction_cubit.dart';
import '../../../transaction/presentation/cubit/transaction_state.dart';

class ProdukDaftarPage extends StatefulWidget {
  const ProdukDaftarPage({super.key});

  @override
  State<ProdukDaftarPage> createState() => _ProdukDaftarPageState();
}

class _ProdukDaftarPageState extends State<ProdukDaftarPage> {
  late DateTime _selectedDate;
  late DateTime _currentWeekStart;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _currentWeekStart = _getStartOfWeek(_selectedDate);
    _loadProductsForSelectedDate();
  }

  DateTime _getStartOfWeek(DateTime date) {
    // 1 = Monday, 7 = Sunday
    final daysToSubtract = date.weekday - 1;
    return date.subtract(Duration(days: daysToSubtract));
  }

  void _loadProductsForSelectedDate() {
    context.read<StockCubit>().loadProducts(date: _selectedDate);
  }

  bool _canEdit() {
    // True if _selectedDate >= Monday of the actual current week.
    final actualNow = DateTime.now();
    final actualWeekStart = _getStartOfWeek(DateTime(actualNow.year, actualNow.month, actualNow.day));
    return _selectedDate.isAfter(actualWeekStart.subtract(const Duration(seconds: 1)));
  }

  void _prevWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
      // Optionally update _selectedDate to the same weekday in the previous week
      _selectedDate = _selectedDate.subtract(const Duration(days: 7));
    });
    _loadProductsForSelectedDate();
  }

  void _nextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
      _selectedDate = _selectedDate.add(const Duration(days: 7));
    });
    _loadProductsForSelectedDate();
  }

  Widget _buildWeekNavigator() {
    final actualNow = DateTime.now();
    final actualWeekStart = _getStartOfWeek(DateTime(actualNow.year, actualNow.month, actualNow.day));
    
    String weekTitle;
    if (_currentWeekStart == actualWeekStart) {
      weekTitle = 'Minggu Ini';
    } else if (_currentWeekStart == actualWeekStart.subtract(const Duration(days: 7))) {
      weekTitle = 'Minggu Lalu';
    } else {
      final endOfWeek = _currentWeekStart.add(const Duration(days: 6));
      weekTitle = '${DateFormat('dd MMM').format(_currentWeekStart)} - ${DateFormat('dd MMM').format(endOfWeek)}';
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(icon: const Icon(Icons.arrow_left), onPressed: _prevWeek),
              Text(weekTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(icon: const Icon(Icons.arrow_right), onPressed: _nextWeek),
            ],
          ),
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, index) {
                final date = _currentWeekStart.add(Duration(days: index));
                final isSelected = date == _selectedDate;
                final isToday = date == DateTime(actualNow.year, actualNow.month, actualNow.day);
                
                String dayName = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][index];
                if (isToday) dayName = 'Hari Ini';

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                    _loadProductsForSelectedDate();
                  },
                  child: Container(
                    width: 60,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade300),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayName, 
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey, 
                            fontSize: 12, 
                            fontWeight: isToday ? FontWeight.bold : FontWeight.normal
                          )
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd').format(date), 
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black, 
                            fontSize: 18, 
                            fontWeight: FontWeight.bold
                          )
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daftar Produk'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildWeekNavigator(),
          Expanded(
            child: BlocListener<TransactionCubit, TransactionState>(
              listener: (context, state) {
                if (state is TransactionSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  _loadProductsForSelectedDate(); // Refresh list to reflect 0 stock
                } else if (state is TransactionError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              child: BlocConsumer<StockCubit, StockState>(
                listener: (context, state) {
                if (state is StockActionSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.success,
                    ),
                  );
                } else if (state is StockError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              buildWhen: (previous, current) {
                return current is StockLoading || current is StockLoaded || current is StockError;
              },
              builder: (context, state) {
                if (state is StockLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is StockLoaded) {
                  final products = state.products;
                  if (products.isEmpty) {
                    return const Center(
                      child: Text('Belum ada produk untuk tanggal ini.'),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _showDetailBottomSheet(context, product),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Harga: ${CurrencyFormatter.formatRupiah(product.sellingPrice)} / ${product.unit}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      if (product.stockQuantity <= 0)
                                        Row(
                                          children: [
                                            const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 16),
                                            const SizedBox(width: 4),
                                            const Text(
                                              'Habis Terjual',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.success,
                                              ),
                                            ),
                                          ],
                                        )
                                      else
                                        Text(
                                          'Stok: ${product.stockQuantity} ${product.unit}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Terakhir Diperbarui: ${product.updatedAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(product.updatedAt!) : '-'}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_canEdit())
                                  IconButton(
                                    icon: const Icon(Icons.more_vert),
                                    onPressed: () => _showActionBottomSheet(context, product),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            ),
          ),
        ],
      ),
      floatingActionButton: _canEdit()
          ? FloatingActionButton(
              tooltip: 'Tambah Produk via Kalkulator',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => KalkulatorPorsiPage(targetDate: _selectedDate),
                  ),
                ).then((_) => _loadProductsForSelectedDate());
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.calculate, color: Colors.white),
            )
          : null,
    );
  }

  void _showActionBottomSheet(BuildContext context, Product product) {
    if (!_canEdit()) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: AppColors.info),
              title: const Text('Edit Produk'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProdukFormPage(product: product)),
                ).then((_) => _loadProductsForSelectedDate());
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_box, color: AppColors.secondary),
              title: const Text('Kelola Stok'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => StokUpdateFormPage(product: product)),
                ).then((_) => _loadProductsForSelectedDate());
              },
            ),
            if (product.stockQuantity > 0)
              ListTile(
                leading: const Icon(Icons.monetization_on, color: AppColors.success),
                title: const Text('Stok Habis Terjual', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(ctx);
                  _konfirmasiTerjualHabis(context, product);
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppColors.error),
              title: const Text('Hapus Produk', style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(ctx);
                _konfirmasiHapus(context, product.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailBottomSheet(BuildContext context, Product product) {
    final untungPerPcs = (product.sellingPrice) - (product.purchasePrice);
    final pendapatanIdeal = (product.totalPortionPcs ?? 0) * product.sellingPrice;
    final keuntunganBersih = pendapatanIdeal - (product.totalModalPrice ?? 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, controller) => SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                product.name,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Divider(color: Colors.black, thickness: 1),
              const SizedBox(height: 16),
              
              _buildDetailRow('Harga Modal', CurrencyFormatter.formatRupiah(product.totalModalPrice ?? 0)),
              _buildDetailRow('Berat Modal', '${product.totalModalWeight ?? 0} gram'),
              _buildDetailRow('Jumlah Pcs', '${product.totalPortionPcs ?? 0} pcs'),
              _buildDetailRow('Berat / pcs', '${product.portionWeight ?? 0} gram'),
              _buildDetailRow('Untung / pcs', CurrencyFormatter.formatRupiah(untungPerPcs)),
              _buildDetailRow('Harga Jual', CurrencyFormatter.formatRupiah(product.sellingPrice)),
              _buildDetailRow('Stok', '${product.stockQuantity} pcs'),
              _buildDetailRow('Pendapatan Ideal', CurrencyFormatter.formatRupiah(pendapatanIdeal)),
              _buildDetailRow('Keuntungan Bersih', CurrencyFormatter.formatRupiah(keuntunganBersih)),
              
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              
              Text(
                'Terakhir Diubah : ${product.updatedAt != null ? DateFormat('dd/MM/yyyy HH:mm:ss').format(product.updatedAt!) : '-'}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                'Catatan : ${product.notes ?? '-'}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.black87)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _konfirmasiHapus(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: const Text('Apakah Bunda yakin ingin menghapus produk ini? Data stok akan ikut terhapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<StockCubit>().deleteProduct(id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _konfirmasiTerjualHabis(BuildContext context, Product product) {
    final sisaStok = product.stockQuantity;
    final pendapatan = sisaStok * product.sellingPrice;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Stok Habis Terjual'),
        content: Text(
          'Apakah Bunda yakin ingin mencatat seluruh sisa stok ${product.name} ($sisaStok ${product.unit}) sebagai terjual habis?\n\n'
          'Pendapatan sebesar ${CurrencyFormatter.formatRupiah(pendapatan.toInt())} akan otomatis dicatat ke transaksi penjualan.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TransactionCubit>().recordQuickSoldOut(product);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: const Text('Ya, Catat Terjual', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
