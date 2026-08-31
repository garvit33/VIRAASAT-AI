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
  final List<String> imageUrls;
  final bool giTagVerified;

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
    required this.imageUrls,
    required this.giTagVerified,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      artisanStory: json['artisanStory'] ?? '',
      origin: json['origin'] ?? '',
      material: json['material'] ?? '',
      craftTechnique: json['craftTechnique'] ?? '',
      category: json['category'] ?? '',
      language: json['language'] ?? 'English',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      imageUrls: List<String>.from(
        json['imageUrls'] ?? [],
      ),
      giTagVerified: json['giTagVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'artisanStory': artisanStory,
      'origin': origin,
      'material': material,
      'craftTechnique': craftTechnique,
      'category': category,
      'language': language,
      'price': price,
      'imageUrls': imageUrls,
      'giTagVerified': giTagVerified,
    };
  }
}