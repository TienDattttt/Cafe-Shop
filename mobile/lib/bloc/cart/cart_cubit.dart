import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/product.dart';

class CartCubit extends Cubit<List<Product>> {
  CartCubit() : super([]);

  double get total => state.fold(0, (sum, p) => sum + p.price);

  void add(Product product) {
    emit([...state, product]);
  }

  void removeAt(int index) {
    final newList = List<Product>.from(state)..removeAt(index);
    emit(newList);
  }

  void clear() => emit([]);
}
