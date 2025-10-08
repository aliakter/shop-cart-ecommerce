// data/category_data.dart
import '../models/category.dart';
class CategoryData {
  static List<Category> getCategories() {
    return [
  Category(id: '1', name: 'For You', imageUrl: 'assets/images/for-you.jpg'),
  Category(id: '2', name: 'Women', imageUrl: 'assets/images/women.jpg'),
  Category(id: '3', name: 'Men', imageUrl: 'assets/images/men.jpg'),
  Category(id: '4', name: 'Electronics', imageUrl: 'assets/images/electronics.jpg'),
    ];
  }
}