class Product {
  final String? id;
  final String name;
  final String description;
  final String region;
  final String language;
  final double price;
  final String? imageUrl;

  const Product({
    this.id,
    required this.name,
    required this.description,
    required this.region,
    required this.language,
    required this.price,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      region: json['region'] ?? '',
      language: json['language'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'region': region,
      'language': language,
      'price': price,
      'imageUrl': imageUrl,
    };
  }
}