import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

class FaqGuideModal extends StatelessWidget {
  const FaqGuideModal({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FaqGuideModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Modal Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.help_center_rounded,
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
                      'Panduan Penggunaan & FAQ',
                      style: AppTheme.headingTextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pertanyaan sering diajukan & cara pakai aplikasi',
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
          const SizedBox(height: 12),

          // FAQ List
          Expanded(
            child: ListView(
              children: [
                _buildFaqCategorySection(
                  categoryTitle: 'Umum & Operasional Offline',
                  icon: Icons.phone_android_rounded,
                  items: [
                    _FaqItemData(
                      question: 'Apakah Bunda+ bisa dipakai tanpa internet?',
                      answer:
                          'BISA 100%! Bunda+ dirancang dengan sistem Offline-First. Seluruh transaksi, pencatatan stok, dan laporan keuntungan tersimpan di HP Anda tanpa butuh internet. Internet hanya dipakai untuk Bunda AI dan cek update.',
                    ),
                    _FaqItemData(
                      question: 'Siapa saja yang cocok menggunakan Bunda+?',
                      answer:
                          'Pedagang sayur rumahan, pemilik warung kelontong, pedagang makanan/jajanan, dan pelaku UMKM kecil yang ingin mencatat keuangan tanpa rumus akuntansi yang rumit.',
                    ),
                  ],
                ),
                _buildFaqCategorySection(
                  categoryTitle: 'Kasir & Pencatatan Penjualan',
                  icon: Icons.point_of_sale_rounded,
                  items: [
                    _FaqItemData(
                      question: 'Bagaimana cara mencatat penjualan harian?',
                      answer:
                          '1. Di Halaman Beranda, tekan tombol orange [+ Catat Penjualan].\n2. Pilih barang yang dibeli pelanggan.\n3. Masukkan jumlah (pcs, gram, atau kg).\n4. Tekan Simpan Transaksi. Untung bersih harian otomatis terhitung!',
                    ),
                    _FaqItemData(
                      question: 'Apakah stok otomatis berkurang saat jual barang?',
                      answer:
                          'Ya! Setiap kali transaksi disimpan, stok barang di katalog otomatis terpotong sesuai kuantitas yang dijual.',
                    ),
                    _FaqItemData(
                      question: 'Di mana saya bisa melihat riwayat penjualan minggu ini?',
                      answer:
                          'Di Halaman Beranda pada bagian "Histori Aktivitas Terakhir" atau tekan [Lihat Laporan Mingguan] untuk melihat grafik laba rugi.',
                    ),
                  ],
                ),
                _buildFaqCategorySection(
                  categoryTitle: 'Kelola Stok & Katalog Barang',
                  icon: Icons.inventory_2_rounded,
                  items: [
                    _FaqItemData(
                      question: 'Bagaimana cara menambah barang jualan baru?',
                      answer:
                          'Masuk ke Tab Stok ➔ Tekan tombol [+ Tambah Produk] ➔ Isi nama barang, harga modal (beli), harga jual, dan stok awal (pilih satuan pcs/gram/kg).',
                    ),
                    _FaqItemData(
                      question: 'Bagaimana cara update stok jika baru belanja pasar?',
                      answer:
                          'Masuk ke Tab Stok ➔ Pilih barang yang dibeli ➔ Tekan ikon Edit Stok / Tambah Stok ➔ Masukkan jumlah stok baru ➔ Simpan.',
                    ),
                    _FaqItemData(
                      question: 'Bagaimana tanda jika stok barang mau habis?',
                      answer:
                          'Aplikasi akan memberikan warna peringatan orange (Low Stock Alert) pada barang yang stoknya di bawah batas minimum.',
                    ),
                  ],
                ),
                _buildFaqCategorySection(
                  categoryTitle: 'Kalkulator Porsi & Modal',
                  icon: Icons.calculate_rounded,
                  items: [
                    _FaqItemData(
                      question: 'Apa fungsi Kalkulator Porsi?',
                      answer:
                          'Kalkulator Porsi membantu pedagang makanan/lauk pauk (seperti sayur matang, sop, atau bumbu) menghitung modal total dan membaginya ke harga jual per bungkus/porsi secara akurat.',
                    ),
                    _FaqItemData(
                      question: 'Bagaimana cara pakainya?',
                      answer:
                          'Masuk ke Tab Stok ➔ Tekan tombol [Kalkulator Porsi] ➔ Masukkan total belanja modal & jumlah porsi ➔ Aplikasi otomatis menghitung estimasi harga jual minimal!',
                    ),
                  ],
                ),
                _buildFaqCategorySection(
                  categoryTitle: 'Asisten Pintar Bunda AI',
                  icon: Icons.auto_awesome_rounded,
                  items: [
                    _FaqItemData(
                      question: 'Apa saja yang bisa ditanyakan ke Bunda AI?',
                      answer:
                          'Anda bisa menanyakan untung bersih minggu ini, barang apa yang habis, produk paling laris, meminta dibuatkan porsi resep, hingga menambah stok barang secara langsung via chat!',
                    ),
                    _FaqItemData(
                      question: 'Bagaimana cara menambah stok via Bunda AI?',
                      answer:
                          'Cukup ketik pesan seperti: "Bunda, tolong tambah stok Bayam 5 kg harga beli 2000". Bunda AI akan memproses dan menampilkan kartu hijau konfirmasi.',
                    ),
                  ],
                ),
                _buildFaqCategorySection(
                  categoryTitle: 'Cadangkan & Pulihkan Data',
                  icon: Icons.cloud_sync_rounded,
                  items: [
                    _FaqItemData(
                      question: 'Mengapa saya perlu melakukan Cadangkan Data?',
                      answer:
                          'Agar data penjualan dan stok Anda tidak hilang jika HP rusak, terhapus, atau ketika Anda berganti ke HP baru.',
                    ),
                    _FaqItemData(
                      question: 'Bagaimana cara pindah data ke HP baru?',
                      answer:
                          '1. Di HP lama: Masuk Pengaturan ➔ Cadangkan Data ➔ Simpan file backup ke WA/Google Drive.\n2. Di HP baru: Install Bunda+ ➔ Pengaturan ➔ Pulihkan Data ➔ Pilih file backup tadi.',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti & Tutup'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqCategorySection({
    required String categoryTitle,
    required IconData icon,
    required List<_FaqItemData> items,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          categoryTitle,
          style: AppTheme.bodyTextStyle(fontWeight: FontWeight.bold),
        ),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Q: ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item.question,
                          style: AppTheme.bodyTextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'A: ',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item.answer,
                          style: AppTheme.bodyTextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FaqItemData {
  final String question;
  final String answer;

  _FaqItemData({required this.question, required this.answer});
}
