import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/product/product_event.dart';
import 'package:shop_cart/blocs/product/product_state.dart';
import 'package:shop_cart/repositories/product_repository.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;

  ProductBloc({required this.productRepository}) : super(ProductInitial()) {
    on<AddProduct>(_onAddProduct);
    on<UpdateProduct>(_onUpdateProduct);
    on<DeleteProduct>(_onDeleteProduct);
  }

  Future<void> _onAddProduct(AddProduct event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      await productRepository.addProduct(event.product);
      emit(ProductOperationSuccess());
    } catch (e) {
      emit(ProductOperationFailure(e.toString()));
    }
  }

  Future<void> _onUpdateProduct(UpdateProduct event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      await productRepository.updateProduct(event.product);
      emit(ProductOperationSuccess());
    } catch (e) {
      emit(ProductOperationFailure(e.toString()));
    }
  }

  Future<void> _onDeleteProduct(DeleteProduct event, Emitter<ProductState> emit) async {
    emit(ProductLoading());
    try {
      await productRepository.deleteProduct(event.productId);
      emit(ProductOperationSuccess());
    } catch (e) {
      emit(ProductOperationFailure(e.toString()));
    }
  }
}
