// Removed unused imports
import '../models/category.dart';
import '../models/stream.dart';
import '../models/replay.dart';
import '../models/deal.dart';
import '../models/upcoming.dart';
import '../models/seller.dart';

class HomeRepository {

  Future<List<Category>> fetchCategories() async {
    // Simulated API call with dummy data
    await Future.delayed(Duration(seconds: 1)); // Simulate network delay
    return [
      Category(id: '1', name: 'For You', imageUrl: 'assets/images/for-you.jpg'),
      Category(id: '2', name: 'Women', imageUrl: 'assets/images/women.jpg'),
      Category(id: '3', name: 'Men', imageUrl: 'assets/images/men.jpg'),
      Category(id: '4', name: 'Electronics', imageUrl: 'assets/images/electronics.jpg'),
    ];
  }

  Future<List<LiveStream>> fetchOngoingStreams() async {
    await Future.delayed(Duration(seconds: 1));
    return [
      LiveStream(
        // Fixed debug stream ID to match the host publishing stream for testing
        streamID: 'live_shop_001',
        title: 'Trending Bag',
        viewers: 4200, // Converted to int for consistency
        imageUrl: 'images/live_stream1.jpg',
      ),
      LiveStream(
        // Another card can point to the same fixed stream for testing convenience
        streamID: 'live_shop_001',
        title: 'Tech Gadg',
        viewers: 3800, // Converted to int for consistency
        imageUrl: 'images/live_stream2.jpg',
      ),
    ];
  }

  Future<List<Replay>> fetchReplays() async {
    await Future.delayed(Duration(seconds: 1));
    return [
      Replay(title: 'Jessica', duration: '15:30', imageUrl: 'images/reply1.jpg'),
      Replay(title: 'David Tech', duration: '22:15', imageUrl: 'images/replay2.jpg'),
    ];
  }

// home_repository.dart
Future<List<Deal>> fetchTopDeals() async {
  await Future.delayed(Duration(seconds: 1)); // Simulate network delay
  return [
  // Top deals (wallet moved to dedicated new arrivals endpoint)
    Deal(
      id: '1',
      name: 'Printed Black Sweatshirt',
      imageUrl: 'assets/images/shirt.webp',
      price: '200',
      oldPrice: '100',
      discount: '70',
      color: 'Black',
      size: '40',
      category: 'Clothing & Accessories',
      description: 'Stylish and comfortable printed sweatshirt in black. Perfect for casual wear and layering in all seasons.',
      conditionDetail: 'Good (7/10)',
      returnAvailable: false,
      codAvailable: false,
      replaceAvailable: false,
      seller: 'Seller A',
      sellerRating: 4.5,
      sellerRatingsCount: 100,
      productRating: 4.2,
      ratingsCount: 50,
      reviewsCount: 20,
    ),
    Deal(
      id: '2',
      name: "Lavie Rice Brightening Face Wash",
      imageUrl: 'assets/images/perfumes.webp',
      price: '1399',
      oldPrice: '300',
      discount: '80',
      color: 'Brown',
      size: 'One Size',
      category: 'Electronics',
      description: 'Gentle rice-based face wash that nourishes, brightens, and refreshes your skin with every use.',
      conditionDetail: '',
      returnAvailable: true,
      codAvailable: false,
      replaceAvailable: true,
      seller: 'Seller B',
      sellerRating: 4.0,
      sellerRatingsCount: 50,
      productRating: 4.0,
      ratingsCount: 30,
      reviewsCount: 10,
    ),
    Deal(
      id: '3',
      name: "Canvas School Bag - Unisex",
      imageUrl: 'assets/images/bag.webp',
      price: '100',
      oldPrice: '150',
      discount: '50',
      color: 'Green',
      size: '40',
      category: 'Bag',
      description: 'Durable and spacious canvas school bag for boys and girls. Lightweight, stylish, and perfect for daily school use.',
      conditionDetail: 'Good (7/10)',
      returnAvailable: false,
      codAvailable: true,
      replaceAvailable: false,
      seller: 'Jack',
      sellerRating: 0.0,
      sellerRatingsCount: 0,
      productRating: 0.0,
      ratingsCount: 0,
      reviewsCount: 0,
    ),
    Deal(
      id: '4',
      name: 'Men  Blue Casual Sneakers',
      imageUrl: 'assets/images/shoes.webp',
      price: '56',
      oldPrice: '100',
      discount: '10',
      color: 'Blue',
      size: 'L',
      category: 'Shoes',
      description: 'Trendy blue sneakers for men. Lightweight, comfortable, and ideal for casual outings or daily wear.',
      conditionDetail: 'Fair (5/10)',
      returnAvailable: false,
      codAvailable: true,
      replaceAvailable: false,
      seller: 'Seller D',
      sellerRating: 3.5,
      sellerRatingsCount: 20,
      productRating: 3.8,
      ratingsCount: 10,
      reviewsCount: 5,
    ),
  ];
}

  // New Arrivals (separate endpoint/source)
  Future<List<Deal>> fetchNewArrivals() async {
    await Future.delayed(Duration(milliseconds: 500));
    return [
      Deal(
        id: '0',
        name: 'New Arrival: Minimalist Leather Wallet',
        imageUrl: 'assets/images/wallet.webp',
        price: '899',
        oldPrice: '1299',
        discount: '30',
        color: 'Brown',
        size: 'One Size',
        category: 'Accessories',
        description: 'Sleek and compact leather wallet with RFID protection — perfect for everyday carry.',
        conditionDetail: '',
        returnAvailable: true,
        codAvailable: true,
        replaceAvailable: true,
        seller: 'New Seller',
        sellerRating: 4.6,
        sellerRatingsCount: 12,
        productRating: 4.6,
        ratingsCount: 8,
        reviewsCount: 2,
      ),
      Deal(
        id: '5',
        name: 'New Arrival: Eco Cotton Tee',
        imageUrl: 'assets/images/eco_tee.webp',
        price: '599',
        oldPrice: '899',
        discount: '33',
        color: 'Olive',
        size: 'M',
        category: 'Clothing',
        description: 'Soft eco-friendly cotton tee with a relaxed fit for everyday comfort.',
        conditionDetail: '',
        returnAvailable: true,
        codAvailable: true,
        replaceAvailable: true,
        seller: 'GreenStore',
        sellerRating: 4.4,
        sellerRatingsCount: 45,
        productRating: 4.5,
        ratingsCount: 20,
        reviewsCount: 5,
      ),

      Deal(
        id: '6',
        name: 'New Arrival: Wireless Charger Pad',
        imageUrl: 'assets/images/wireless_charger.webp',
        price: '1299',
        oldPrice: '1699',
        discount: '24',
        color: 'Black',
        size: 'One Size',
        category: 'Electronics',
        description: 'Fast wireless charging pad compatible with Qi-enabled devices.',
        conditionDetail: '',
        returnAvailable: true,
        codAvailable: true,
        replaceAvailable: true,
        seller: 'TechHub',
        sellerRating: 4.3,
        sellerRatingsCount: 78,
        productRating: 4.2,
        ratingsCount: 34,
        reviewsCount: 12,
      ),
    ];
  }

  Future<List<Upcoming>> fetchUpcoming() async {
    await Future.delayed(Duration(seconds: 1));
    return [
    Upcoming(title: 'New Collection Preview', imageUrl: 'images/live_upcom1.jpg', scheduledTime: 'Today 7:30 PM'),
    Upcoming(title: 'Tech Launch Preview', imageUrl: 'images/live_upcom2.jpg', scheduledTime: 'Tomorrow 11:00 AM'),
    ];
  }

 

// home_repository.dart
Future<List<Deal>> fetchProductsByCategory(String categoryName) async {
  await Future.delayed(Duration(seconds: 1));
  final allProducts = await fetchTopDeals();
  
  // Filter by category name
  return allProducts.toList();
  // .where((product) => 
  //   product.category!.toLowerCase() == categoryName.toLowerCase()
  // ).toList();
}



Future<List<Seller>> fetchPopularSellers() async {
  await Future.delayed(Duration(seconds: 1));
  return [
    Seller(
      id: '1',
  name: 'Logan',
  storeName: 'Logan Store',
      username: '@virat769',
      imageUrl: 'assets/images/bag_logo.webp',
      storeCoverImage: 'assets/images/cover_bag.jpeg',
      sellerRating: 4.5,
      location: 'New York, USA',
      isFollowing: false,
    ),
    Seller(
      id: '2',
  name: 'Reece',
  storeName: 'Reece Boutique',
      username: '@etnohouse',
      imageUrl: 'assets/images/cloth_logo.webp',
      storeCoverImage: 'assets/images/cover_cloth.png',
      sellerRating: 4.2, // Added placeholder rating
      location: 'Los Angeles, USA', // Added placeholder location
      isFollowing: false,
    ),
    Seller(
      id: '3',
  name: 'Qoyyum',
  storeName: 'Qoyyum Essentials',
      username: '@mateusz2525',
      imageUrl: 'assets/images/perfume_logo.webp',
      storeCoverImage: 'assets/images/perfume_cover.webp',
      sellerRating: 4.0, // Added placeholder rating
      location: 'Chicago, USA', // Added placeholder location
      isFollowing: false,
    ),
    Seller(
      id: '4',
  name: 'Richard Julius',
  storeName: 'RJ Shoes',
      username: '@rutvikand798',
      imageUrl: 'assets/images/shoes_logo.webp',
      storeCoverImage: 'assets/images/shoes_cover.jpg',
      sellerRating: 3.8, // Added placeholder rating
      location: 'Houston, USA', // Added placeholder location
      isFollowing: false,
    ),
  ];
}
}