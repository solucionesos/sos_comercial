import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/visits/infrastructure/visit_repository_impl.dart';
import '../../features/orders/infrastructure/order_repository_impl.dart';
import '../../features/payments/infrastructure/payment_repository_impl.dart';

abstract class SyncState {}
class SyncInitial extends SyncState {}
class SyncInProgress extends SyncState {}
class SyncSuccess extends SyncState {}
class SyncError extends SyncState {
  final String message;
  SyncError(this.message);
}

class SyncCubit extends Cubit<SyncState> {
  final VisitRepositoryImpl _visitRepo;
  final OrderRepositoryImpl _orderRepo;
  final PaymentRepositoryImpl _paymentRepo;

  SyncCubit(this._visitRepo, this._orderRepo, this._paymentRepo) : super(SyncInitial());

  Future<void> syncAllOfflineData() async {
    emit(SyncInProgress());
    try {
      // 1. Sincronizar pedidos primero y capturar mapas de llaves locales -> IDs Odoo
      final orderMappings = await _orderRepo.syncOfflineOrders();

      // 2. Sincronizar recaudos segundo y capturar mapas de llaves
      final paymentMappings = await _paymentRepo.syncOfflinePayments();

      // 3. Sincronizar visitas al final, pasando los mapas para resolver enlaces en Odoo
      await _visitRepo.syncOfflineVisits(orderMappings, paymentMappings);
      
      emit(SyncSuccess());
    } catch (e) {
      emit(SyncError(e.toString()));
    }
  }
}
