import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/database/models/product.dart';
import '../cubit/stock_cubit.dart';

class ProdukFormPage extends StatefulWidget {
  final Product product;

  const ProdukFormPage({super.key, required this.product});

  @override
  State<ProdukFormPage> createState() => _ProdukFormPageState();
}

class _ProdukFormPageState extends State<ProdukFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _notesController;
  String _selectedUnit = 'kg';
  bool _isPurchasePriceLocked = false;

  final List<String> _unitOptions = ['kg', 'gram', 'pcs'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _purchasePriceController = TextEditingController(
      text: widget.product.purchasePrice.toString(),
    );
    _sellingPriceController = TextEditingController(
      text: widget.product.sellingPrice.toString(),
    );
    _notesController = TextEditingController(text: widget.product.notes ?? '');
    
    if (_unitOptions.contains(widget.product.unit)) {
      _selectedUnit = widget.product.unit;
    }

    _checkUpdates();
  }

  Future<void> _checkUpdates() async {
    final hasUpdates = await context.read<StockCubit>().checkStockUpdates(widget.product.id);
    if (hasUpdates) {
      setState(() {
        _isPurchasePriceLocked = true;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _simpanProduk() {
    if (_formKey.currentState!.validate()) {
      final product = widget.product;
      product.name = _nameController.text;
      product.purchasePrice = int.parse(_purchasePriceController.text);
      product.sellingPrice = int.parse(_sellingPriceController.text);
      product.unit = _selectedUnit;
      product.notes = _notesController.text.isNotEmpty ? _notesController.text : null;
      product.updatedAt = DateTime.now();
      
      context.read<StockCubit>().updateProduct(product);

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
                        Icons.edit_note_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Cara Edit Data Produk',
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
                  title: 'Nama & Satuan Produk',
                  description:
                      'Perbarui nama produk atau tentukan satuan unit utama toko (Kg, Gram, atau Pcs).',
                ),
                _buildInfoStep(
                  step: '2',
                  title: 'Harga Modal',
                  description:
                      'Modal awal kulakan per satuan. Terkunci otomatis jika produk sudah pernah memiliki riwayat mutasi stok.',
                ),
                _buildInfoStep(
                  step: '3',
                  title: 'Harga Jual',
                  description:
                      'Patokan harga jual ke pelanggan yang akan digunakan oleh kasir cepat saat pencatatan transaksi.',
                ),
                _buildInfoStep(
                  step: '4',
                  title: 'Catatan Tambahan',
                  description:
                      'Isikan catatan opsional seperti info supplier atau deskripsi produk untuk acuan Bunda.',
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
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              AppColors.accent.withValues(alpha: 0.25),
              AppColors.background,
            ],
          ),
        ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Edit Produk'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showInfoDialog(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                _konfirmasiHapus(context);
              },
            )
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
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Informasi Dasar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Produk',
                            prefixIcon: Icon(Icons.shopping_basket_outlined, color: AppColors.primary),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Nama produk tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedUnit,
                          borderRadius: BorderRadius.circular(16),
                          dropdownColor: AppColors.surface,
                          elevation: 4,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                          style: AppTheme.monoTextStyle(color: AppColors.text, fontSize: 16),
                          decoration: InputDecoration(
                            labelText: 'Satuan',
                            labelStyle: const TextStyle(color: AppColors.textMuted),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primary, width: 2),
                            ),
                          ),
                          items: _unitOptions.map((String unit) {
                            return DropdownMenuItem(
                              value: unit,
                              child: Row(
                                children: [
                                  Icon(
                                    unit == 'pcs' ? Icons.inventory_2_outlined : (unit == 'kg' ? Icons.scale_rounded : Icons.fitness_center_rounded),
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    unit,
                                    style: AppTheme.monoTextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _selectedUnit = newValue;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 16.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Harga & Keuangan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _purchasePriceController,
                          keyboardType: TextInputType.number,
                          enabled: !_isPurchasePriceLocked,
                          style: AppTheme.monoTextStyle(),
                          decoration: InputDecoration(
                            labelText: 'Harga Beli (Modal)',
                            prefixIcon: const Icon(Icons.monetization_on_outlined, color: AppColors.primary),
                            prefixText: 'Rp ',
                            helperText: _isPurchasePriceLocked ? 'Terkunci karena sudah ada histori stok.' : null,
                            helperStyle: const TextStyle(color: AppColors.warning),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Harga beli tidak boleh kosong';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Masukkan angka yang valid';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _sellingPriceController,
                          keyboardType: TextInputType.number,
                          style: AppTheme.monoTextStyle(),
                          decoration: const InputDecoration(
                            labelText: 'Harga Jual',
                            prefixIcon: Icon(Icons.sell_outlined, color: AppColors.primary),
                            prefixText: 'Rp ',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Harga jual tidak boleh kosong';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Masukkan angka yang valid';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 24.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Catatan / Supplier (Opsional)',
                        prefixIcon: Icon(Icons.notes, color: AppColors.primary),
                      ),
                      maxLines: 2,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _simpanProduk,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Simpan Produk'),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  void _konfirmasiHapus(BuildContext context) {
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
              context.read<StockCubit>().deleteProduct(widget.product.id);
              Navigator.pop(ctx); // Close dialog
              Navigator.pop(context); // Close form
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
