import 'package:flutter/material.dart';
import 'package:ota_update/ota_update.dart';
import '../services/app_release_info.dart';
import '../services/update_service.dart';
import '../theme/app_colors.dart';

class UpdateDialog extends StatefulWidget {
  final AppReleaseInfo releaseInfo;
  
  const UpdateDialog({super.key, required this.releaseInfo});
  
  static void show(BuildContext context, AppReleaseInfo releaseInfo) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => UpdateDialog(releaseInfo: releaseInfo),
    );
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _isDownloading = false;
  String _progress = '0%';
  String _status = 'Mengunduh...';

  void _startDownload() {
    setState(() {
      _isDownloading = true;
    });

    try {
      UpdateService.downloadAndInstallUpdate(widget.releaseInfo.apkDownloadUrl)
          .listen(
        (OtaEvent event) {
          if (mounted) {
            setState(() {
              if (event.status == OtaStatus.DOWNLOADING) {
                _status = 'Mengunduh APK...';
                _progress = '${event.value}%';
              } else if (event.status == OtaStatus.INSTALLING) {
                _status = 'Membuka installer Android...';
                _progress = '100%';
              } else if (event.status == OtaStatus.ALREADY_RUNNING_ERROR) {
                _status = 'Unduhan sudah berjalan.';
              } else if (event.status == OtaStatus.PERMISSION_NOT_GRANTED_ERROR) {
                _status = 'Izin instalasi ditolak. Buka Pengaturan HP > Akses Aplikasi Khusus > Izinkan Penginstalan Aplikasi Tidak Dikenal untuk Bunda+.';
                _isDownloading = false;
              } else if (event.status == OtaStatus.CHECKSUM_ERROR) {
                _status = 'File APK tidak cocok/rusak. Silakan coba lagi.';
                _isDownloading = false;
              } else if (event.status == OtaStatus.INTERNAL_ERROR) {
                _status = 'Gagal mengunduh. Pastikan koneksi internet lancar & ruang memori cukup.';
                _isDownloading = false;
              }
            });
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              _status = 'Gagal mengunduh: $error';
              _isDownloading = false;
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Terjadi kesalahan sistem.';
          _isDownloading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.system_update_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Pembaruan Tersedia!',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Versi ${widget.releaseInfo.version}',
              style: const TextStyle(
                color: AppColors.secondaryDark,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Catatan Rilis:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Container(
            constraints: const BoxConstraints(maxHeight: 150),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: SingleChildScrollView(
              child: Text(
                widget.releaseInfo.releaseNotes,
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ),
          ),
          if (_isDownloading) ...[
            const SizedBox(height: 20),
            Text(
              _status,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.primary.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _progress,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ),
          ]
        ],
      ),
      actions: _isDownloading
          ? [] 
          : [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Nanti Saja', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _startDownload,
                child: const Text('Update Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
    );
  }
}
