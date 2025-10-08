class CartItemData {
  final String id;
  final String userId;
  final String productId;
  final String createdAt;
  final int quantity;
  final String selectedVariationId;
  final String updatedAt;
  final Product product;
  final ProductVariation selectedVariation;

  CartItemData({
    required this.id,
    required this.userId,
    required this.productId,
    required this.createdAt,
    required this.quantity,
    required this.selectedVariationId,
    required this.updatedAt,
    required this.product,
    required this.selectedVariation,
  });

  factory CartItemData.fromJson(Map<String, dynamic> json) {
    return CartItemData(
      id: json['id'] ?? "",
      userId: json['userId'] ?? "",
      productId: json['productId'] ?? "",
      createdAt: json['createdAt'] ?? "",
      quantity: json['quantity'] ?? 0,
      selectedVariationId: json['selectedVariationId'] ?? "",
      updatedAt: json['updatedAt'] ?? "",
      product: json['product'] != null
          ? Product.fromJson(json['product'])
          : Product.empty(),
      selectedVariation: json['selectedVariation'] != null
          ? ProductVariation.fromJson(json['selectedVariation'])
          : ProductVariation.empty(),
    );
  }

  /// Effective price without discount
  double get effectivePrice {
    if (selectedVariation.price > 0) return selectedVariation.price;
    return product.price;
  }

  /// Effective price with discount
  double get effectiveDiscountedPrice {
    if (selectedVariation.discountedPrice > 0) {
      return selectedVariation.discountedPrice;
    }
    return product.discountedPrice;
  }

  /// Total price of this item (without discount)
  double get lineTotal => effectivePrice * quantity;

  /// Total price of this item (with discount)
  double get lineTotalDiscounted => effectiveDiscountedPrice * quantity;

  /// Total discount for this item
  double get lineDiscount => lineTotal - lineTotalDiscounted;
}

class Product {
  final String id;
  final String vendorId;
  final String categoryId;
  final String productId;
  final List<String> images;
  final String brand;
  final String name;
  final String sku;
  final double price;
  final double discountedPrice;
  final int stock;
  final String status;
  final String stockStatus;
  final bool adminApproved;
  final bool isVisible;
  final String description;
  final String publisedDate;
  final String slug;
  final List<String> tags;
  final double weight;
  final String height;
  final String shippingMethod;
  final String? rma;
  final String width;
  final String length;
  final String createdAt;
  final String? warehouseId;
  final String updatedAt;
  final Category category;
  final Vendor vendor;
  final Warehouse? warehouse;

  Product({
    required this.id,
    required this.vendorId,
    required this.categoryId,
    required this.productId,
    required this.images,
    required this.brand,
    required this.name,
    required this.sku,
    required this.price,
    required this.discountedPrice,
    required this.stock,
    required this.status,
    required this.stockStatus,
    required this.adminApproved,
    required this.isVisible,
    required this.description,
    required this.publisedDate,
    required this.slug,
    required this.tags,
    required this.weight,
    required this.height,
    required this.shippingMethod,
    required this.rma,
    required this.width,
    required this.length,
    required this.createdAt,
    required this.warehouseId,
    required this.updatedAt,
    required this.category,
    required this.vendor,
    this.warehouse,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? "",
      vendorId: json['vendorId'] ?? "",
      categoryId: json['categoryId'] ?? "",
      productId: json['productId'] ?? "",
      images: List<String>.from(json['images'] ?? []),
      brand: json['brand'] ?? "",
      name: json['name'] ?? "",
      sku: json['sku'] ?? "",
      price: (json['price'] ?? 0).toDouble(),
      discountedPrice: (json['discountedPrice'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      status: json['status'] ?? "",
      stockStatus: json['stockStatus'] ?? "",
      adminApproved: json['adminApproved'] ?? false,
      isVisible: json['isVisible'] ?? false,
      description: json['description'] ?? "",
      publisedDate: json['publisedDate'] ?? "",
      slug: json['slug'] ?? "",
      tags: List<String>.from(json['tags'] ?? []),
      weight: (json['weight'] ?? 0).toDouble(),
      height: json['height'] ?? "",
      shippingMethod: json['shippingMethod'] ?? "",
      rma: json['RMA'],
      width: json['width'] ?? "",
      length: json['length'] ?? "",
      createdAt: json['createdAt'] ?? "",
      warehouseId: json['warehouseId'],
      updatedAt: json['updatedAt'] ?? "",
      category: json['category'] != null
          ? Category.fromJson(json['category'])
          : Category.empty(),
      vendor: json['vendor'] != null
          ? Vendor.fromJson(json['vendor'])
          : Vendor.empty(),
      warehouse: json['warehouse'] != null
          ? Warehouse.fromJson(json['warehouse'])
          : null,
    );
  }

  factory Product.empty() {
    return Product(
      id: "",
      vendorId: "",
      categoryId: "",
      productId: "",
      images: [],
      brand: "",
      name: "",
      sku: "",
      price: 0,
      discountedPrice: 0,
      stock: 0,
      status: "",
      stockStatus: "",
      adminApproved: false,
      isVisible: false,
      description: "",
      publisedDate: "",
      slug: "",
      tags: [],
      weight: 0,
      height: "",
      shippingMethod: "",
      rma: null,
      width: "",
      length: "",
      createdAt: "",
      warehouseId: null,
      updatedAt: "",
      category: Category.empty(),
      vendor: Vendor.empty(),
      warehouse: null,
    );
  }
}

class ProductVariation {
  final String id;
  final String name;
  final List<String> images;
  final String sku;
  final double discountedPrice;
  final String stockStatus;
  final String status;
  final double weight;
  final String height;
  final String width;
  final String length;
  final String shippingMethod;
  final double price;
  final int stock;
  final String productId;
  final String createdAt;
  final String updatedAt;
  final String? variationsId;

  ProductVariation({
    required this.id,
    required this.name,
    required this.images,
    required this.sku,
    required this.discountedPrice,
    required this.stockStatus,
    required this.status,
    required this.weight,
    required this.height,
    required this.width,
    required this.length,
    required this.shippingMethod,
    required this.price,
    required this.stock,
    required this.productId,
    required this.createdAt,
    required this.updatedAt,
    this.variationsId,
  });

  factory ProductVariation.fromJson(Map<String, dynamic> json) {
    return ProductVariation(
      id: json['id'] ?? "",
      name: json['name'] ?? "",
      images: List<String>.from(json['images'] ?? []),
      sku: json['sku'] ?? "",
      discountedPrice: (json['discountedPrice'] ?? 0).toDouble(),
      stockStatus: json['stockStatus'] ?? "",
      status: json['status'] ?? "",
      weight: (json['weight'] ?? 0).toDouble(),
      height: json['height'] ?? "",
      width: json['width'] ?? "",
      length: json['length'] ?? "",
      shippingMethod: json['shippingMethod'] ?? "",
      price: (json['price'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      productId: json['productId'] ?? "",
      createdAt: json['createdAt'] ?? "",
      updatedAt: json['updatedAt'] ?? "",
      variationsId: json['variationsId'],
    );
  }

  factory ProductVariation.empty() {
    return ProductVariation(
      id: "",
      name: "",
      images: [],
      sku: "",
      discountedPrice: 0,
      stockStatus: "",
      status: "",
      weight: 0,
      height: "",
      width: "",
      length: "",
      shippingMethod: "",
      price: 0,
      stock: 0,
      productId: "",
      createdAt: "",
      updatedAt: "",
      variationsId: null,
    );
  }
}

class Category {
  final String id;
  final String name;
  final String slug;

  Category({required this.id, required this.name, required this.slug});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? "",
      name: json['name'] ?? "",
      slug: json['slug'] ?? "",
    );
  }

  factory Category.empty() {
    return Category(id: "", name: "", slug: "");
  }
}

class Vendor {
  final String id;
  final String? storeName;

  Vendor({required this.id, this.storeName});

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] ?? "",
      storeName: json['storeName'],
    );
  }

  factory Vendor.empty() {
    return Vendor(id: "", storeName: null);
  }
}

class Warehouse {
  final String id;
  final String name;
  final String address;

  Warehouse({
    required this.id,
    required this.name,
    required this.address,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: json['id'] ?? "",
      name: json['name'] ?? "",
      address: json['address'] ?? "",
    );
  }
}
