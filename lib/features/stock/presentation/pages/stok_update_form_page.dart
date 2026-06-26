import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/database/models/product.dart';
import '../cubit/stock_cubit.dart';

class StokUpdateFormPage extends StatefulWidget {
  final Product product;

  const StokUpdateFormPage({Key? key, required this.product}) : super(key: key);

  @override
  _StokUpdateFormPageState createState() => _StokUpdateFormPageState();
}

class _StokUpdateFormPageState extends State<StokUpdateFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _quantityController;
  late TextEditingController _notesController;
  String _updateType = 'in'; // 'in', 'out', 'adjustment'

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController();
    _notesController = TextEditingController();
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
      if (_updateType == 'out') {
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
        title: const Text('Kelola Stok Barang'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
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
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'in',
                    label: Text('Tambah Stok'),
                    icon: Icon(Icons.add_circle),
                  ),
                  ButtonSegment<String>(
                    value: 'out',
                    label: Text('Kurangi Stok'),
                    icon: Icon(Icons.remove_circle),
                  ),
                ],
                selected: <String>{_updateType},
                onSelectionChanged: (Set<String> newSelection) {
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
                  labelText: 'Jumlah yang ${_updateType == 'in' ? 'ditambah' : 'dikurangi'}',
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
                  backgroundColor: _updateType == 'in' ? AppColors.success : AppColors.warning,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                child: Text(_updateType == 'in' ? 'Tambah Stok' : 'Kurangi Stok'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
