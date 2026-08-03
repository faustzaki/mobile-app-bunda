import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/database/models/product.dart';
import '../cubit/stock_cubit.dart';
import '../cubit/stock_state.dart';

class KalkulatorPorsiPage extends StatefulWidget {
  final DateTime? targetDate;

  const KalkulatorPorsiPage({super.key, this.targetDate});

  @override
  State<KalkulatorPorsiPage> createState() => _KalkulatorPorsiPageState();
}

class _KalkulatorPorsiPageState extends State<KalkulatorPorsiPage> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _namaSayurController;
  late TextEditingController _totalBeratController;
  late TextEditingController _totalHargaModalController;
  late TextEditingController _untungPerPcsController;
  late TextEditingController _hargaJualController;
  late TextEditingController _catatanController;

  bool _isHargaJualEditable = false;
  String _beratUnit = 'Gram'; // 'Gram' or 'Kg'

  // Output variables
  int _rIdeal = 0;
  double _nKasar = 0.0;
  int _nFull = 0;
  int _wPcs = 0;
  int _wSisa = 0;

  @override
  void initState() {
    super.initState();
    _namaSayurController = TextEditingController();
    _totalBeratController = TextEditingController();
    _totalHargaModalController = TextEditingController();
    _untungPerPcsController = TextEditingController();
    _hargaJualController = TextEditingController(text: '10000'); // Default Rp10.000
    _catatanController = TextEditingController();

    _totalBeratController.addListener(_kalkulasi);
    _totalHargaModalController.addListener(_kalkulasi);
    _untungPerPcsController.addListener(_kalkulasi);
    _hargaJualController.addListener(_kalkulasi);
  }

  @override
  void dispose() {
    _namaSayurController.dispose();
    _totalBeratController.dispose();
    _totalHargaModalController.dispose();
    _untungPerPcsController.dispose();
    _hargaJualController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  void _kalkulasi() {
    _hitung(fromPcsButton: false);
  }

  void _kalkulasiDariPcs() {
    _hitung(fromPcsButton: true);
  }

  void _hitung({bool fromPcsButton = false}) {
    if (_totalBeratController.text.isEmpty ||
        _totalHargaModalController.text.isEmpty ||
        _untungPerPcsController.text.isEmpty ||
        _hargaJualController.text.isEmpty) {
      setState(() {
        _rIdeal = 0;
        _nKasar = 0.0;
        _nFull = 0;
        _wPcs = 0;
        _wSisa = 0;
      });
      return;
    }

    final inputBerat = double.tryParse(_totalBeratController.text.replaceAll(',', '.')) ?? 0;
    final totalBerat = _beratUnit == 'Kg' ? inputBerat * 1000 : inputBerat;
    final totalModal = int.tryParse(_totalHargaModalController.text.replaceAll('.', '')) ?? 0;
    final hargaJual = int.tryParse(_hargaJualController.text.replaceAll('.', '')) ?? 10000;

    if (hargaJual <= 0) return;

    double nKasar = 0;
    int nFull = 0;
    
    if (fromPcsButton) {
      nFull = _nFull;
      nKasar = nFull.toDouble();
      
      if (nFull > 0) {
        final modalPerPcs = totalModal / nFull;
        final untungPerPcs = hargaJual - modalPerPcs;
        
        _untungPerPcsController.removeListener(_kalkulasi);
        
        String untungStr = untungPerPcs.round().toString();
        String formatted = '';
        int c = 0;
        for (int i = untungStr.length - 1; i >= 0; i--) {
          if (c > 0 && c % 3 == 0) formatted = '.$formatted';
          formatted = untungStr[i] + formatted;
          c++;
        }
        
        _untungPerPcsController.text = formatted;
        _untungPerPcsController.addListener(_kalkulasi);
      }
    } else {
      final untungPerPcs = int.tryParse(_untungPerPcsController.text.replaceAll('.', '')) ?? 0;
      final modalPerPcs = hargaJual - untungPerPcs;
      
      if (modalPerPcs > 0) {
        nKasar = totalModal / modalPerPcs;
        nFull = nKasar.floor();
      } else {
        nKasar = 0;
        nFull = 0;
      }
    }

    final rIdeal = nKasar * hargaJual;
    final wPcs = nKasar > 0 ? (totalBerat / nKasar).round() : 0;

    int wSisa = (totalBerat - (nFull * wPcs)).round();
    if (wSisa < 0) wSisa = 0;

    setState(() {
      _rIdeal = rIdeal.round();
      if (!fromPcsButton) {
        _nKasar = nKasar;
        _nFull = nFull;
      } else {
        _nKasar = nKasar;
      }
      _wPcs = wPcs;
      _wSisa = wSisa;
    });
  }

  void _simpanKeStok() {
    if (_formKey.currentState!.validate() && _nFull > 0) {
      final totalModal = int.tryParse(_totalHargaModalController.text.replaceAll('.', '')) ?? 0;
      final hargaJual = int.tryParse(_hargaJualController.text.replaceAll('.', '')) ?? 10000;
      
      final purchasePrice = (totalModal / _nFull).round();

      final inputBerat = double.tryParse(_totalBeratController.text.replaceAll(',', '.')) ?? 0;
      final totalBerat = _beratUnit == 'Kg' ? inputBerat * 1000 : inputBerat;
      final now = widget.targetDate ?? DateTime.now();

      final product = Product()
        ..name = _namaSayurController.text
        ..purchasePrice = purchasePrice
        ..sellingPrice = hargaJual
        ..stockQuantity = _nFull.toDouble()
        ..unit = 'pcs'
        ..totalModalPrice = totalModal
        ..totalModalWeight = totalBerat
        ..totalPortionPcs = _nFull
        ..portionWeight = _wPcs
        ..notes = _catatanController.text.isNotEmpty ? _catatanController.text : null
        ..createdAt = now
        ..updatedAt = now;

      context.read<StockCubit>().addProduct(product);
    } else if (_nFull <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pcs Penuh tidak boleh 0!'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    int minPcs = 1;
    int maxPcs = 999999;
    
    final totalModalStr = _totalHargaModalController.text.replaceAll('.', '');
    final hargaJualStr = _hargaJualController.text.replaceAll('.', '');
    final totalBeratStr = _totalBeratController.text.replaceAll(',', '.');
    
    final totalModal = int.tryParse(totalModalStr) ?? 0;
    final hargaJual = int.tryParse(hargaJualStr) ?? 10000;
    final keuntunganBersih = (_nFull * hargaJual) - totalModal;

    if (totalModalStr.isNotEmpty && hargaJualStr.isNotEmpty) {
      if (hargaJual > 0) {
        minPcs = (totalModal / hargaJual).ceil();
        if (minPcs < 1) minPcs = 1;
      }
    }

    if (totalBeratStr.isNotEmpty) {
      final inputBerat = double.tryParse(totalBeratStr) ?? 0;
      final totalBerat = _beratUnit == 'Kg' ? inputBerat * 1000 : inputBerat;
      if (totalBerat > 0) {
        maxPcs = (totalBerat / 80).floor(); // Batas agar berat per pcs >= 80 gram
        if (maxPcs < minPcs) maxPcs = minPcs; // Pastikan maxPcs tidak lebih kecil dari minPcs
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kalkulator Porsi'),
      ),
      body: BlocListener<StockCubit, StockState>(
        listener: (context, state) {
          if (state is StockActionSuccess) {
            Navigator.pop(context); // Kembali ke halaman stok jika sukses
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _namaSayurController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Sayur (Contoh: Bayam)',
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _totalBeratController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: AppTheme.monoTextStyle(),
                        decoration: const InputDecoration(
                          labelText: 'Total Berat Modal',
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        value: _beratUnit,
                        isExpanded: true,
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
                        items: ['Gram', 'Kg'].map((String unit) {
                          return DropdownMenuItem<String>(
                            value: unit,
                            child: Row(
                              children: [
                                Icon(
                                  unit == 'Kg' ? Icons.scale_rounded : Icons.fitness_center_rounded,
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
                              _beratUnit = newValue;
                            });
                            _kalkulasi();
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _totalHargaModalController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorInputFormatter()],
                  style: AppTheme.monoTextStyle(),
                  decoration: const InputDecoration(
                    labelText: 'Total Harga Modal (Rp)',
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _untungPerPcsController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorInputFormatter()],
                  style: AppTheme.monoTextStyle(),
                  decoration: const InputDecoration(
                    labelText: 'Untung per Pcs (Rp)',
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onDoubleTap: () {
                    setState(() {
                      _isHargaJualEditable = true;
                    });
                  },
                  child: TextFormField(
                    controller: _hargaJualController,
                    keyboardType: TextInputType.number,
                    enabled: _isHargaJualEditable,
                    inputFormatters: [ThousandsSeparatorInputFormatter()],
                    style: AppTheme.monoTextStyle(),
                    decoration: const InputDecoration(
                      labelText: 'Harga Jual per Pcs (Ketuk 2x untuk ubah)',
                      fillColor: AppColors.surface,
                      filled: true,
                    ),
                    validator: (value) => value == null || value.isEmpty ? 'Wajib diisi' : null,
                  ),
                ),
                const SizedBox(height: 24),
                
                // PANEL OUTPUT
                Card(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Hasil Perhitungan (Otomatis):', 
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                        ),
                        const Divider(),
                        _buildOutputRow('Total Pendapatan Ideal', CurrencyFormatter.formatRupiah(_rIdeal)),
                        _buildOutputRow('Keuntungan Bersih', CurrencyFormatter.formatRupiah(keuntunganBersih), isHighlight: true, color: AppColors.success),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Pcs Didapatkan', style: TextStyle(fontSize: 14)),
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      Icons.remove_circle_outline, 
                                      color: _nFull > minPcs ? AppColors.primary : Colors.grey,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: _nFull > minPcs 
                                      ? () {
                                          setState(() {
                                            _nFull--;
                                          });
                                          _kalkulasiDariPcs();
                                        }
                                      : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    '$_nFull Pcs', 
                                    style: const TextStyle(
                                      fontSize: 16, 
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton(
                                    icon: Icon(
                                      Icons.add_circle_outline, 
                                      color: _nFull < maxPcs ? AppColors.primary : Colors.grey,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: _nFull < maxPcs
                                      ? () {
                                          setState(() {
                                            _nFull++;
                                          });
                                          _kalkulasiDariPcs();
                                        }
                                      : null,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (_nKasar != _nFull && !_nKasar.isNaN && _nKasar > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4.0),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '(Desimal: ${_nKasar.toStringAsFixed(1)})',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ),
                          ),
                        _buildOutputRow('Berat per-pcs', '$_wPcs Gram', isHighlight: true),
                        _buildOutputRow('Sisa Gram', '$_wSisa Gram', isHighlight: true, color: AppColors.error),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                TextFormField(
                  controller: _catatanController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan / Supplier',
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _simpanKeStok,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Simpan ke Stok'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOutputRow(String label, String value, {bool isHighlight = false, Color color = AppColors.primary}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            value, 
            style: AppTheme.monoTextStyle(
              fontSize: isHighlight ? 16 : 14, 
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
              color: isHighlight ? color : AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    String newText = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    String formattedText = '';
    int count = 0;
    for (int i = newText.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        formattedText = '.$formattedText';
      }
      formattedText = newText[i] + formattedText;
      count++;
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}
