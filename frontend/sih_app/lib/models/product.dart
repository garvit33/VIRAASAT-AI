class Product {
  final String? id;
  final String? artisanId;

  final String craftTitle;
  final String craftStory;
  final String? localDescription;

  final String primaryMaterial;
  final List<String> secondaryMaterials;
  final String craftTechnique;
  final String category;

  final double priceInr;
  final int availableStock;

  final String? artisanLocation;
  final List<String> tags;

  final String? transcript;
  final String? translatedInput;

  final String? aiProvider;
  final double? aiConfidence;
  final List<String> aiWarnings;

  final String? imageUrl;
  final String status;

  const Product({
    this.id,
    this.artisanId,
    required this.craftTitle,
    required this.craftStory,
    this.localDescription,
    required this.primaryMaterial,
    this.secondaryMaterials = const [],
    required this.craftTechnique,
    required this.category,
    required this.priceInr,
    required this.availableStock,
    this.artisanLocation,
    this.tags = const [],
    this.transcript,
    this.translatedInput,
    this.aiProvider,
    this.aiConfidence,
    this.aiWarnings = const [],
    this.imageUrl,
    this.status = 'draft',
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString(),
      artisanId: json['artisan_id']?.toString(),

      craftTitle: json['craft_title']?.toString() ?? '',
      craftStory: json['craft_story']?.toString() ?? '',
      localDescription: json['local_description']?.toString(),

      primaryMaterial: json['primary_material']?.toString() ?? '',
      secondaryMaterials: _strings(json['secondary_materials']),
      craftTechnique: json['craft_technique']?.toString() ?? '',
      category: json['category']?.toString() ?? '',

      priceInr: (json['price_inr'] as num?)?.toDouble() ?? 0,
      availableStock: (json['available_stock'] as num?)?.toInt() ?? 0,

      artisanLocation: json['artisan_location']?.toString(),
      tags: _strings(json['tags']),

      transcript: json['transcript']?.toString(),
      translatedInput: json['translated_input']?.toString(),

      aiProvider: json['ai_provider']?.toString(),
      aiConfidence: (json['ai_confidence'] as num?)?.toDouble(),
      aiWarnings: _strings(json['ai_warnings']),

      imageUrl: json['image_url']?.toString(),
      status: json['status']?.toString() ?? 'draft',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (artisanId != null) 'artisan_id': artisanId,

      'craft_title': craftTitle,
      'craft_story': craftStory,
      'local_description': localDescription,

      'primary_material': primaryMaterial,
      'secondary_materials': secondaryMaterials,
      'craft_technique': craftTechnique,
      'category': category,

      'price_inr': priceInr,
      'available_stock': availableStock,

      'artisan_location': artisanLocation,
      'tags': tags,

      'transcript': transcript,
      'translated_input': translatedInput,

      'ai_provider': aiProvider,
      'ai_confidence': aiConfidence,
      'ai_warnings': aiWarnings,

      'image_url': imageUrl,
      'status': status,
    };
  }

  Product copyWith({
    String? id,
    String? artisanId,
    String? craftTitle,
    String? craftStory,
    String? localDescription,
    String? primaryMaterial,
    List<String>? secondaryMaterials,
    String? craftTechnique,
    String? category,
    double? priceInr,
    int? availableStock,
    String? artisanLocation,
    List<String>? tags,
    String? transcript,
    String? translatedInput,
    String? aiProvider,
    double? aiConfidence,
    List<String>? aiWarnings,
    String? imageUrl,
    String? status,
  }) {
    return Product(
      id: id ?? this.id,
      artisanId: artisanId ?? this.artisanId,

      craftTitle: craftTitle ?? this.craftTitle,
      craftStory: craftStory ?? this.craftStory,
      localDescription: localDescription ?? this.localDescription,

      primaryMaterial: primaryMaterial ?? this.primaryMaterial,
      secondaryMaterials:
          secondaryMaterials ?? this.secondaryMaterials,
      craftTechnique: craftTechnique ?? this.craftTechnique,
      category: category ?? this.category,

      priceInr: priceInr ?? this.priceInr,
      availableStock:
          availableStock ?? this.availableStock,

      artisanLocation:
          artisanLocation ?? this.artisanLocation,
      tags: tags ?? this.tags,

      transcript: transcript ?? this.transcript,
      translatedInput:
          translatedInput ?? this.translatedInput,

      aiProvider: aiProvider ?? this.aiProvider,
      aiConfidence:
          aiConfidence ?? this.aiConfidence,
      aiWarnings:
          aiWarnings ?? this.aiWarnings,

      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
    );
  }

  static List<String> _strings(Object? value) {
    if (value is! List) {
      return const [];
    }

    return value
        .map((item) => item.toString())
        .where((item) => item.trim().isNotEmpty)
        .toList();
  }
}