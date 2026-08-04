import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar_community/isar.dart';

import 'package:intl/date_symbol_data_local.dart';

import 'core/theme/app_theme.dart';
import 'core/database/isar_service.dart';

// Repositories & Data Sources
import 'features/stock/data/datasources/stock_local_data_source.dart';
import 'features/stock/data/repositories/stock_repository_impl.dart';
import 'features/stock/domain/repositories/stock_repository.dart';

// Use Cases
import 'features/stock/domain/usecases/get_products.dart';
import 'features/stock/domain/usecases/add_product.dart';
import 'features/stock/domain/usecases/get_stock_logs.dart';
import 'features/stock/domain/usecases/update_product.dart';
import 'features/stock/domain/usecases/delete_product.dart';
import 'features/stock/domain/usecases/update_stock.dart';
import 'features/stock/domain/usecases/check_stock_updates.dart';

// Presentation
import 'features/stock/presentation/cubit/stock_cubit.dart';

// Dashboard Modules
import 'features/dashboard/data/datasources/dashboard_local_data_source.dart';
import 'features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'features/dashboard/domain/repositories/dashboard_repository.dart';
import 'features/dashboard/domain/usecases/get_dashboard_summary.dart';
import 'features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'features/dashboard/presentation/pages/main_navigation_page.dart';

// Transaction Modules
import 'features/transaction/data/datasources/transaction_local_data_source.dart';
import 'features/transaction/data/repositories/transaction_repository_impl.dart';
import 'features/transaction/domain/repositories/transaction_repository.dart';
import 'features/transaction/domain/usecases/get_transactions.dart';
import 'features/transaction/domain/usecases/record_transaction.dart';
import 'features/transaction/presentation/cubit/transaction_cubit.dart';
import 'features/transaction/presentation/cubit/weekly_report_cubit.dart';

// Settings Modules
import 'features/settings/data/datasources/settings_local_data_source.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/domain/repositories/settings_repository.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';

// AI Chat Modules
import 'features/ai_chat/domain/repositories/ai_repository.dart';
import 'features/ai_chat/data/repositories/ai_repository_impl.dart';
import 'features/ai_chat/presentation/cubit/ai_chat_cubit.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  
  // Initialize Isar DB
  final isarService = IsarService();
  final isar = await isarService.db;

  runApp(BundaApp(isar: isar, isarService: isarService));
}

class BundaApp extends StatelessWidget {
  final Isar isar;
  final IsarService isarService;

  const BundaApp({super.key, required this.isar, required this.isarService});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<StockLocalDataSource>(
          create: (context) => StockLocalDataSourceImpl(isar),
        ),
        RepositoryProvider<StockRepository>(
          create: (context) => StockRepositoryImpl(
            context.read<StockLocalDataSource>(),
          ),
        ),
        RepositoryProvider<DashboardLocalDataSource>(
          create: (context) => DashboardLocalDataSourceImpl(isar),
        ),
        RepositoryProvider<DashboardRepository>(
          create: (context) => DashboardRepositoryImpl(
            context.read<DashboardLocalDataSource>(),
          ),
        ),
        RepositoryProvider<TransactionLocalDataSource>(
          create: (context) => TransactionLocalDataSourceImpl(isar),
        ),
        RepositoryProvider<TransactionRepository>(
          create: (context) => TransactionRepositoryImpl(
            context.read<TransactionLocalDataSource>(),
          ),
        ),
        RepositoryProvider<SettingsLocalDataSource>(
          create: (context) => SettingsLocalDataSourceImpl(isarService),
        ),
        RepositoryProvider<SettingsRepository>(
          create: (context) => SettingsRepositoryImpl(
            context.read<SettingsLocalDataSource>(),
          ),
        ),
        RepositoryProvider<AiRepository>(
          create: (context) => AiRepositoryImpl(isar),
        ),
        RepositoryProvider<GetStockLogs>(
          create: (context) => GetStockLogs(context.read<StockRepository>()),
        ),
        // Use cases can be provided dynamically or through a simple locator
        // For simplicity, we create them inside BlocProvider below
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<DashboardCubit>(
            create: (context) => DashboardCubit(
              getDashboardSummaryUseCase: GetDashboardSummary(context.read<DashboardRepository>()),
            ),
          ),
          BlocProvider<StockCubit>(
            create: (context) => StockCubit(
              getProductsUseCase: GetProducts(context.read<StockRepository>()),
              addProductUseCase: AddProduct(context.read<StockRepository>()),
              updateProductUseCase: UpdateProduct(context.read<StockRepository>()),
              deleteProductUseCase: DeleteProduct(context.read<StockRepository>()),
              updateStockUseCase: UpdateStock(context.read<StockRepository>()),
              checkStockUpdatesUseCase: CheckStockUpdates(context.read<StockRepository>()),
              getStockLogsUseCase: GetStockLogs(context.read<StockRepository>()),
            ),
          ),
          BlocProvider<TransactionCubit>(
            create: (context) => TransactionCubit(
              getTransactionsUseCase: GetTransactions(context.read<TransactionRepository>()),
              recordTransactionUseCase: RecordTransaction(context.read<TransactionRepository>()),
            ),
          ),
          BlocProvider<WeeklyReportCubit>(
            create: (context) => WeeklyReportCubit(
              getTransactionsUseCase: GetTransactions(context.read<TransactionRepository>()),
            ),
          ),
          BlocProvider<SettingsCubit>(
            create: (context) => SettingsCubit(
              repository: context.read<SettingsRepository>(),
            ),
          ),
          BlocProvider<AiChatCubit>(
            create: (context) => AiChatCubit(
              aiRepository: context.read<AiRepository>(),
              isar: isar,
            ),
          ),
        ],
        child: MaterialApp(
          title: 'Bunda+',
          theme: AppTheme.lightTheme,
          home: const MainNavigationPage(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
