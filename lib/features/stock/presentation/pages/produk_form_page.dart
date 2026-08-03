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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Produk'),
        actions: [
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
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Produk',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama produk tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _purchasePriceController,
                keyboardType: TextInputType.number,
                enabled: !_isPurchasePriceLocked,
                style: AppTheme.monoTextStyle(),
                decoration: const InputDecoration(
                  labelText: 'Harga Beli (Modal)',
                  prefixText: 'Rp ',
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
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan / Supplier',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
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
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _simpanProduk,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simpan Produk'),
              ),
            ],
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
