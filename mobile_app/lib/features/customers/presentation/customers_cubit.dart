import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/entities/customer.dart';
import '../infrastructure/customer_repository_impl.dart';

abstract class CustomersState {}

class CustomersInitial extends CustomersState {}

class CustomersLoading extends CustomersState {}

class CustomersLoaded extends CustomersState {
  final List<Customer> customers;
  CustomersLoaded(this.customers);
}

class CustomersError extends CustomersState {
  final String message;
  CustomersError(this.message);
}

class CustomersCubit extends Cubit<CustomersState> {
  final CustomerRepositoryImpl _repository;

  CustomersCubit(this._repository) : super(CustomersInitial());

  Future<void> loadCustomers() async {
    emit(CustomersLoading());
    try {
      final customers = await _repository.getCustomers();
      emit(CustomersLoaded(customers));
    } catch (e) {
      emit(CustomersError(e.toString()));
    }
  }
}
