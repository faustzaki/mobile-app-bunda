import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/update_service.dart';
import '../../../../core/widgets/update_dialog.dart';
import 'dashboard_page.dart';
import '../../../stock/presentation/pages/produk_daftar_page.dart';
import '../../../ai_chat/presentation/pages/ai_chat_page.dart';
import '../../../transaction/presentation/pages/pencatatan_penjualan_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/dashboard_cubit.dart';
import '../../../stock/presentation/cubit/stock_cubit.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForUpdates();
    });
  }

  Future<void> _checkForUpdates() async {
    final releaseInfo = await UpdateService.checkUpdate();
    if (releaseInfo != null && releaseInfo.hasUpdate && mounted) {
      UpdateDialog.show(context, releaseInfo);
    }
  }

  void _onSelectTab(int index) {
    setState(() {
      _currentIndex = index;
    });
    if (index == 0) {
      context.read<DashboardCubit>().loadDashboard();
    } else if (index == 1) {
      context.read<StockCubit>().loadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const DashboardPage(),
      const ProdukDaftarPage(),
      AiChatPage(onSelectTab: _onSelectTab),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onSelectTab,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Stok',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Bunda AI',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PencatatanPenjualanPage()),
                );
                if (context.mounted) {
                  context.read<DashboardCubit>().loadDashboard();
                  context.read<StockCubit>().loadProducts();
                }
              },
              backgroundColor: AppColors.secondary,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}
