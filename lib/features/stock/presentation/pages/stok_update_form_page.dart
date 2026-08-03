import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';
import '../../domain/usecases/get_stock_logs.dart';
import '../cubit/stock_cubit.dart';
import 'package:intl/intl.dart';

class StokUpdateFormPage extends StatefulWidget {
  final Product product;

  const StokUpdateFormPage({super.key, required this.product});

  @override
  State<StokUpdateFormPage> createState() => _StokUpdateFormPageState();
}

class _StokUpdateFormPageState extends State<StokUpdateFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _quantityController;
  late TextEditingController _notesController;
  StockLogType _updateType = StockLogType.stockIn;
  late Future<List<StockLog>> _stockLogsFuture;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController();
    _notesController = TextEditingController();
    _stockLogsFuture = context.read<GetStockLogs>().call(widget.product.id);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _simpanStok() {
    if (_formKey.currentState!.validate()) {
      double quantityChange = double.parse(_quantityController.text.replaceAll(',', '.'));
      
      // If type is out (rusak/dibuang), change should be negative
      if (_updateType == StockLogType.stockOut) {
        quantityChange = -quantityChange.abs();
      } else {
        quantityChange = quantityChange.abs();
      }

      context.read<StockCubit>().updateStock(
        productId: widget.product.id,
        quantityChange: quantityChange,
        type: _updateType,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        purchasePrice: widget.product.purchasePrice, // Uses current purchase price
      );

      Navigator.pop(context);
    }
  }

  void _showInfoDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: AppColors.surface,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.inventory_2_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Cara Kelola Stok Barang',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: AppColors.border, height: 1),
                const SizedBox(height: 16),
                _buildInfoStep(
                  step: '1',
                  title: 'Tambah Stok (+)',
                  description:
                      'Digunakan saat baru kulakan atau ada pasokan barang baru yang masuk ke toko.',
                ),
                _buildInfoStep(
                  step: '2',
                  title: 'Kurangi Stok (-)',
                  description:
                      'Digunakan untuk mencatat barang busuk, basi, rusak, atau terbuang di luar transaksi kasir.',
                ),
                _buildInfoStep(
                  step: '3',
                  title: 'Catatan Opsional',
                  description:
                      'Tambahkan keterangan sumber supplier atau pemicu barang dibuang sebagai rekam jejak.',
                ),
                _buildInfoStep(
                  step: '4',
                  title: 'Riwayat Otomatis',
                  description:
                      'Semua histori mutasi stok akan langsung tercatat dan dapat dilihat pada panel bagian bawah.',
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Saya Mengerti'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoStep({
    required String step,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                step,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withValues(alpha: 0.15),
              AppColors.background,
            ],
          ),
        ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Kelola Stok Barang'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showInfoDialog(context),
            ),
          ],
        ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: AppColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        widget.product.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Stok Saat Ini: ${widget.product.stockQuantity} ${widget.product.unit}',
                        style: const TextStyle(fontSize: 16, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
              Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Pilih Jenis Update:',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<StockLogType>(
                        segments: [
                          ButtonSegment<StockLogType>(
                            value: StockLogType.stockIn,
                            label: Text('Tambah', style: AppTheme.bodyTextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          ButtonSegment<StockLogType>(
                            value: StockLogType.stockOut,
                            label: Text('Kurangi', style: AppTheme.bodyTextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                        ],
                        selected: <StockLogType>{_updateType},
                        onSelectionChanged: (Set<StockLogType> newSelection) {
                          setState(() {
                            _updateType = newSelection.first;
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _quantityController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Jumlah yang ${_updateType == StockLogType.stockIn ? 'ditambah' : 'dikurangi'}',
                          suffixText: widget.product.unit,
                          prefixIcon: Icon(
                            _updateType == StockLogType.stockIn ? Icons.add_box_outlined : Icons.indeterminate_check_box_outlined,
                            color: _updateType == StockLogType.stockIn ? AppColors.success : AppColors.warning,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Jumlah tidak boleh kosong';
                          }
                          if (double.tryParse(value.replaceAll(',', '.')) == null) {
                            return 'Masukkan angka yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan (Opsional)',
                          hintText: 'Contoh: Kulakan di pasar induk, Barang busuk, dll',
                          prefixIcon: Icon(Icons.notes, color: AppColors.primary),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _simpanStok,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _updateType == StockLogType.stockIn ? AppColors.success : AppColors.warning,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: AppTheme.bodyTextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        child: Text(_updateType == StockLogType.stockIn ? 'Simpan Penambahan Stok' : 'Simpan Pengurangan Stok'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'Riwayat Perubahan Stok',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              FutureBuilder<List<StockLog>>(
                future: _stockLogsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text('Gagal memuat histori: ${snapshot.error}', style: const TextStyle(color: AppColors.error));
                  }
                  final logs = snapshot.data;
                  if (logs == null || logs.isEmpty) {
                    return const Text('Belum ada histori perubahan stok.', style: TextStyle(color: Colors.grey));
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: logs.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      final isStockIn = log.type == StockLogType.stockIn;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: isStockIn ? AppColors.success.withValues(alpha: 0.2) : AppColors.warning.withValues(alpha: 0.2),
                          child: Icon(
                            isStockIn ? Icons.add_circle : Icons.remove_circle,
                            color: isStockIn ? AppColors.success : AppColors.warning,
                          ),
                        ),
                        title: Text(
                          '${isStockIn ? '+' : '-'}${log.quantity} ${widget.product.unit}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isStockIn ? AppColors.success : AppColors.warning,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('dd MMM yyyy, HH:mm').format(log.timestamp),
                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                            if (log.notes != null && log.notes!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text('Catatan: ${log.notes}', style: const TextStyle(fontSize: 13)),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
      ),
      ),
    );
  }
}
