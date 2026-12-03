import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/entities/product.dart';
import '../infrastructure/catalog_repository_impl.dart';

abstract class CatalogState {}

class CatalogInitial extends CatalogState {}

class CatalogLoading extends CatalogState {}

class CatalogLoaded extends CatalogState {
  final List<Product> products;
  CatalogLoaded(this.products);
}

class CatalogError extends CatalogState {
  final String message;
  CatalogError(this.message);
}

class CatalogCubit extends Cubit<CatalogState> {
  final CatalogRepositoryImpl _repository;

  CatalogCubit(this._repository) : super(CatalogInitial());

  Future<void> loadCatalog() async {
    emit(CatalogLoading());
    try {
      final products = await _repository.getProducts();
      emit(CatalogLoaded(products));
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }
}
