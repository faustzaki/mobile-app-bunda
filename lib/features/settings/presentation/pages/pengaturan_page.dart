import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

import '../../../../core/services/update_service.dart';
import '../../../../core/widgets/update_dialog.dart';

import '../widgets/faq_guide_modal.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    context.read<SettingsCubit>().loadProfile();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appVersion = info.version;
        });
      }
    } catch (_) {}
  }

  void _showFaqGuideModal(BuildContext context) {
    FaqGuideModal.show(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        centerTitle: true,
      ),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state is SettingsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is SettingsBackupSuccess) {
            Share.shareXFiles([XFile(state.filePath)], text: 'Backup Data Bunda+');
          } else if (state is SettingsRestoreSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Data berhasil dipulihkan!'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          String? lastBackupText;
          if (state is SettingsLoaded && state.profile.lastBackupAt != null) {
            final date = DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(state.profile.lastBackupAt!);
            lastBackupText = 'Terakhir dicadangkan: $date';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section 1: Backup/Restore
                Text('Data & Cadangan', style: AppTheme.headingTextStyle(fontSize: 18)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (lastBackupText != null) ...[
                          Row(
                            children: [
                              const Icon(Icons.info_outline, color: AppColors.info, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  lastBackupText,
                                  style: AppTheme.bodyTextStyle(fontSize: 13, color: AppColors.textMuted),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => context.read<SettingsCubit>().backupData(),
                            icon: const Icon(Icons.cloud_upload_outlined),
                            label: const Text('Cadangkan Data'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: () async {
                              final result = await FilePicker.platform.pickFiles(
                                type: FileType.custom,
                                allowedExtensions: ['json'],
                              );
                              if (result != null && result.files.single.path != null) {
                                if (!context.mounted) return;
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Pulihkan Data?'),
                                    content: const Text('Data saat ini akan ditimpa dengan data dari file backup. Lanjutkan?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          context.read<SettingsCubit>().restoreData(result.files.single.path!);
                                        },
                                        child: const Text('Pulihkan'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.cloud_download_outlined, color: AppColors.primary),
                            label: const Text('Pulihkan Data', style: TextStyle(color: AppColors.primary)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Section 3: About
                Text('Bantuan & Informasi', style: AppTheme.headingTextStyle(fontSize: 18)),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.help_outline, color: AppColors.primary),
                        title: const Text('Panduan Penggunaan & FAQ'),
                        subtitle: const Text('Tanya jawab umum & petunjuk operasional'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showFaqGuideModal(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.system_update_rounded, color: AppColors.primary),
                        title: const Text('Cek Pembaruan Aplikasi'),
                        subtitle: const Text('Unduh versi terbaru secara langsung'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (ctx) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                          );
                          final releaseInfo = await UpdateService.checkUpdate();
                          if (context.mounted) {
                            Navigator.pop(context); // close loading
                            if (releaseInfo != null && releaseInfo.hasUpdate) {
                              UpdateDialog.show(context, releaseInfo);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Aplikasi Anda sudah versi terbaru.'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            }
                          }
                        },
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              'assets/images/Logo dalam Bunda+ Dark.svg',
                              width: 80,
                              height: 80,
                            ),
                            const SizedBox(height: 16),
                            Text('Bunda+', style: AppTheme.headingTextStyle(fontSize: 20)),
                            const SizedBox(height: 4),
                            Text('Versi $_appVersion', style: AppTheme.bodyTextStyle(color: AppColors.textMuted)),
                            const SizedBox(height: 12),
                            Text(
                              'Aplikasi Pencatatan Keuangan & Stok Sederhana untuk Usaha Rumahan & Pedagang Sayur.',
                              textAlign: TextAlign.center,
                              style: AppTheme.bodyTextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}
