import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_dashboard_summary.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final GetDashboardSummary getDashboardSummaryUseCase;

  DashboardCubit({required this.getDashboardSummaryUseCase}) : super(DashboardInitial());

  Future<void> loadDashboard() async {
    emit(DashboardLoading());
    try {
      final summary = await getDashboardSummaryUseCase();
      emit(DashboardLoaded(summary));
    } catch (e) {
      emit(DashboardError('Gagal memuat dashboard: $e'));
    }
  }
}
