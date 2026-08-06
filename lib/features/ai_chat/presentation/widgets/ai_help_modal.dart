import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

class AiHelpModal extends StatelessWidget {
  final void Function(String prompt) onSelectPrompt;

  const AiHelpModal({super.key, required this.onSelectPrompt});

  static void show(BuildContext context, {required void Function(String prompt) onSelectPrompt}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AiHelpModal(onSelectPrompt: onSelectPrompt),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tentang Bunda AI',
                      style: AppTheme.headingTextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Asisten Pintar Keuangan & Stok Usaha Anda',
                      style: AppTheme.bodyTextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Scrollable Content
          Expanded(
            child: ListView(
              children: [
                Text(
                  'Kemampuan Utama Bunda AI',
                  style: AppTheme.headingTextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                _buildAiCapabilityCard(
                  icon: Icons.analytics_outlined,
                  title: 'Analisis Penjualan & Untung Rugi',
                  desc:
                      'Tanyakan omzet, keuntungan bersih harian/mingguan, atau produk yang paling banyak dibeli pembeli.',
                  sample: '“Berapa untung bersih saya minggu ini?”',
                ),
                _buildAiCapabilityCard(
                  icon: Icons.inventory_2_outlined,
                  title: 'Manajemen Stok & Kelola Barang',
                  desc:
                      'Cek sisa stok barang, ketahui produk yang habis, atau perbarui stok langsung dari chat.',
                  sample: '“Tambah stok Bayam 10 kg harga beli 2000”',
                ),
                _buildAiCapabilityCard(
                  icon: Icons.calculate_outlined,
                  title: 'Kalkulator Porsi & Modal Masakan',
                  desc:
                      'Minta Bunda AI menghitungkan estimasi harga jual per porsi agar tidak rugi modal.',
                  sample: '“Hitung modal sop buntut untuk 30 porsi”',
                ),
                _buildAiCapabilityCard(
                  icon: Icons.flash_on_outlined,
                  title: 'Catat Penjualan Cepat',
                  desc:
                      'Ketik produk yang terjual habis secara instan tanpa perlu repot pilih menu kasir.',
                  sample: '“Terjual habis kangkung”',
                ),
                const SizedBox(height: 16),
                Text(
                  'Tips Penggunaan Interaktif',
                  style: AppTheme.headingTextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.info.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_outline, color: AppColors.info),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Jika aksi stok berhasil dieksekusi, Bunda AI akan menampilkan kartu konfirmasi hijau. Tekan tombol [Lihat di Tab Stok] di kartu tersebut untuk langsung berpindah ke katalog!',
                          style: AppTheme.bodyTextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Coba Tanya Sekarang (Tekan untuk mengirim):',
                  style: AppTheme.headingTextStyle(fontSize: 15),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildPromptChip(context, 'Berapa untung bersih minggu ini?'),
                    _buildPromptChip(context, 'Barang apa yang stoknya habis?'),
                    _buildPromptChip(context, 'Berapa sisa stok Bayam?'),
                    _buildPromptChip(context, 'Hitung modal porsi 20 pax'),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiCapabilityCard({
    required IconData icon,
    required String title,
    required String desc,
    required String sample,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyTextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: AppTheme.bodyTextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Contoh: $sample',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: AppColors.primaryHover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromptChip(BuildContext context, String prompt) {
    return ActionChip(
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.primary),
      label: Text(
        prompt,
        style: const TextStyle(fontSize: 12, color: AppColors.primary),
      ),
      onPressed: () {
        Navigator.pop(context);
        onSelectPrompt(prompt);
      },
    );
  }
}
