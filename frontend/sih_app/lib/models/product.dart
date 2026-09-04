class Product {
  final String? id;
  final String name;
  final String description;
  final String artisanStory;

  final String origin;
  final String material;
  final String craftTechnique;
  final String category;
  final String language;

  final double price;
  final int stockQuantity;

  final String hsnCode;

  final bool giTagVerified;
  final String giCertificateNumber;

  final List<String> imageUrls;

  final String status;

  const Product({
    this.id,
    required this.name,
    required this.description,
    required this.artisanStory,
    required this.origin,
    required this.material,
    required this.craftTechnique,
    required this.category,
    required this.language,
    required this.price,
    required this.stockQuantity,
    required this.hsnCode,
    required this.giTagVerified,
    required this.giCertificateNumber,
    required this.imageUrls,
    this.status = 'draft',
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString(),

      name: json['name']?.toString() ?? '',

      description:
          json['description']?.toString() ?? '',

      artisanStory:
          json['artisan_story']?.toString() ?? '',

      origin:
          json['origin']?.toString() ?? '',

      material:
          json['material']?.toString() ?? '',

      craftTechnique:
          json['craft_technique']?.toString() ?? '',

      category:
          json['category']?.toString() ?? '',

      language:
          json['language']?.toString() ?? 'Hindi',

      price:
          (json['price'] as num?)?.toDouble() ?? 0,

      stockQuantity:
          (json['stock_quantity'] as num?)?.toInt() ?? 0,

      hsnCode:
          json['hsn_code']?.toString() ?? '',

      giTagVerified:
          json['gi_tag_verified'] as bool? ?? false,

      giCertificateNumber:
          json['gi_certificate_number']?.toString() ?? '',

      imageUrls:
          List<String>.from(
        json['image_urls'] ?? const [],
      ),

      status:
          json['status']?.toString() ?? 'draft',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,

      'name': name,
      'description': description,
      'artisan_story': artisanStory,

      'origin': origin,
      'material': material,
      'craft_technique': craftTechnique,
      'category': category,
      'language': language,

      'price': price,
      'stock_quantity': stockQuantity,

      'hsn_code': hsnCode,

      'gi_tag_verified': giTagVerified,
      'gi_certificate_number': giCertificateNumber,

      'image_urls': imageUrls,

      'status': status,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? artisanStory,
    String? origin,
    String? material,
    String? craftTechnique,
    String? category,
    String? language,
    double? price,
    int? stockQuantity,
    String? hsnCode,
    bool? giTagVerified,
    String? giCertificateNumber,
    List<String>? imageUrls,
    String? status,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      artisanStory: artisanStory ?? this.artisanStory,
      origin: origin ?? this.origin,
      material: material ?? this.material,
      craftTechnique: craftTechnique ?? this.craftTechnique,
      category: category ?? this.category,
      language: language ?? this.language,
      price: price ?? this.price,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      hsnCode: hsnCode ?? this.hsnCode,
      giTagVerified: giTagVerified ?? this.giTagVerified,
      giCertificateNumber:
          giCertificateNumber ?? this.giCertificateNumber,
      imageUrls: imageUrls ?? this.imageUrls,
      status: status ?? this.status,
    );
  }
}