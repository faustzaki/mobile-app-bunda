import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';
import '../../domain/usecases/get_stock_logs.dart';
import '../cubit/stock_cubit.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Kelola Stok Barang',
          style: GoogleFonts.syne(fontWeight: FontWeight.bold),
        ),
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
              const SizedBox(height: 24),
              const Text(
                'Pilih Jenis Update:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<StockLogType>(
                segments: [
                  ButtonSegment<StockLogType>(
                    value: StockLogType.stockIn,
                    label: Text('Tambah Stok', style: GoogleFonts.syne(fontWeight: FontWeight.w600)),
                    icon: const Icon(Icons.add_circle),
                  ),
                  ButtonSegment<StockLogType>(
                    value: StockLogType.stockOut,
                    label: Text('Kurangi Stok', style: GoogleFonts.syne(fontWeight: FontWeight.w600)),
                    icon: const Icon(Icons.remove_circle),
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
                  border: const OutlineInputBorder(),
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
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _simpanStok,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _updateType == StockLogType.stockIn ? AppColors.success : AppColors.warning,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: Text(_updateType == StockLogType.stockIn ? 'Tambah Stok' : 'Kurangi Stok'),
              ),
              const SizedBox(height: 32),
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
    );
  }
}
