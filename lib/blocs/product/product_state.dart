
abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductOperationSuccess extends ProductState {}

class ProductOperationFailure extends ProductState {
  final String error;
  ProductOperationFailure(this.error);
}
