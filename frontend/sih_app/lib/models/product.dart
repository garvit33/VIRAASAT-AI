class Product {
  final String? id;
  final String artisanId;
  final String artisanName;

  // Core listing fields
  final String title;
  final String description;
  final String category;
  final List<String> materials;
  final int priceInr;
  final String imageUrl;
  final String? audioUrl;

  // Status / timestamps
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? publishedAt;

  // AI / localization
  final String localDescription;
  final String sourceLanguageCode;
  final String? craftTitle;
  final String? craftStory;
  final String? primaryMaterial;
  final List<String> secondaryMaterials;
  final String? craftTechnique;
  final String? hsnTaxCode;
  final int? marketPriceMin;
  final int? marketPriceMax;
  final String? transcript;
  final String? translatedInput;
  final String? aiProvider;
  final double? aiConfidence;
  final List<String> aiWarnings;

  // Product details
  final int availableStock;
  final double? lengthCm;
  final double? widthCm;
  final double? heightCm;
  final double? weightGrams;
  final String? color;
  final String? careInstructions;
  final int? productionTimeDays;
  final String? artisanLocation;
  final List<String> tags;

  const Product({
    this.id,
    required this.artisanId,
    required this.artisanName,
    required this.title,
    required this.description,
    required this.category,
    required this.materials,
    required this.priceInr,
    required this.imageUrl,
    this.audioUrl,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.publishedAt,
    required this.localDescription,
    required this.sourceLanguageCode,
    this.craftTitle,
    this.craftStory,
    this.primaryMaterial,
    required this.secondaryMaterials,
    this.craftTechnique,
    this.hsnTaxCode,
    this.marketPriceMin,
    this.marketPriceMax,
    required this.availableStock,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
    this.weightGrams,
    this.color,
    this.careInstructions,
    this.productionTimeDays,
    this.artisanLocation,
    required this.tags,
    this.transcript,
    this.translatedInput,
    this.aiProvider,
    this.aiConfidence,
    required this.aiWarnings,
  });


  Product copyWith({
    String? id,
    String? artisanId,
    String? artisanName,
    String? title,
    String? description,
    String? category,
    List<String>? materials,
    int? priceInr,
    String? imageUrl,
    String? audioUrl,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? publishedAt,
    String? localDescription,
    String? sourceLanguageCode,
    String? craftTitle,
    String? craftStory,
    String? primaryMaterial,
    List<String>? secondaryMaterials,
    String? craftTechnique,
    String? hsnTaxCode,
    int? marketPriceMin,
    int? marketPriceMax,
    int? availableStock,
    double? lengthCm,
    double? widthCm,
    double? heightCm,
    double? weightGrams,
    String? color,
    String? careInstructions,
    int? productionTimeDays,
    String? artisanLocation,
    List<String>? tags,
    String? transcript,
    String? translatedInput,
    String? aiProvider,
    double? aiConfidence,
    List<String>? aiWarnings,
  }) {
    return Product(
      id: id ?? this.id,
      artisanId: artisanId ?? this.artisanId,
      artisanName: artisanName ?? this.artisanName,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      materials: materials ?? this.materials,
      priceInr: priceInr ?? this.priceInr,
      imageUrl: imageUrl ?? this.imageUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      publishedAt: publishedAt ?? this.publishedAt,
      localDescription: localDescription ?? this.localDescription,
      sourceLanguageCode: sourceLanguageCode ?? this.sourceLanguageCode,
      craftTitle: craftTitle ?? this.craftTitle,
      craftStory: craftStory ?? this.craftStory,
      primaryMaterial: primaryMaterial ?? this.primaryMaterial,
      secondaryMaterials: secondaryMaterials ?? this.secondaryMaterials,
      craftTechnique: craftTechnique ?? this.craftTechnique,
      hsnTaxCode: hsnTaxCode ?? this.hsnTaxCode,
      marketPriceMin: marketPriceMin ?? this.marketPriceMin,
      marketPriceMax: marketPriceMax ?? this.marketPriceMax,
      availableStock: availableStock ?? this.availableStock,
      lengthCm: lengthCm ?? this.lengthCm,
      widthCm: widthCm ?? this.widthCm,
      heightCm: heightCm ?? this.heightCm,
      weightGrams: weightGrams ?? this.weightGrams,
      color: color ?? this.color,
      careInstructions: careInstructions ?? this.careInstructions,
      productionTimeDays: productionTimeDays ?? this.productionTimeDays,
      artisanLocation: artisanLocation ?? this.artisanLocation,
      tags: tags ?? this.tags,
      transcript: transcript ?? this.transcript,
      translatedInput: translatedInput ?? this.translatedInput,
      aiProvider: aiProvider ?? this.aiProvider,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      aiWarnings: aiWarnings ?? this.aiWarnings,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String?,
      artisanId: json['artisan_id'] as String? ?? '',
      artisanName: json['artisan_name'] as String? ?? '',

      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      materials: _stringList(json['materials']),
      priceInr: _intValue(json['price_inr']),
      imageUrl: json['image_url'] as String? ?? '',
      audioUrl: json['audio_url'] as String?,

      status: json['status'] as String? ?? 'draft',
      createdAt: _dateTime(json['created_at']),
      updatedAt: _dateTime(json['updated_at']),
      publishedAt: _dateTime(json['published_at']),

      localDescription: json['local_description'] as String? ?? '',
      sourceLanguageCode:
          json['source_language_code'] as String? ?? 'unknown',

      craftTitle: json['craft_title'] as String?,
      craftStory: json['craft_story'] as String?,
      primaryMaterial: json['primary_material'] as String?,
      secondaryMaterials: _stringList(json['secondary_materials']),
      craftTechnique: json['craft_technique'] as String?,
      hsnTaxCode: json['hsn_tax_code'] as String?,
      marketPriceMin: _nullableInt(json['market_price_min']),
      marketPriceMax: _nullableInt(json['market_price_max']),

      availableStock: _intValue(json['available_stock']),
      lengthCm: _doubleValue(json['length_cm']),
      widthCm: _doubleValue(json['width_cm']),
      heightCm: _doubleValue(json['height_cm']),
      weightGrams: _doubleValue(json['weight_grams']),
      color: json['color'] as String?,
      careInstructions: json['care_instructions'] as String?,
      productionTimeDays: _nullableInt(json['production_time_days']),
      artisanLocation: json['artisan_location'] as String?,
      tags: _stringList(json['tags']),

      transcript: json['transcript'] as String?,
      translatedInput: json['translated_input'] as String?,
      aiProvider: json['ai_provider'] as String?,
      aiConfidence: _doubleValue(json['ai_confidence']),
      aiWarnings: _stringList(json['ai_warnings']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'artisan_id': artisanId,
      'artisan_name': artisanName,

      'title': title,
      'description': description,
      'category': category,
      'materials': materials,
      'price_inr': priceInr,
      'image_url': imageUrl,
      'audio_url': audioUrl,

      'status': status,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (publishedAt != null) 'published_at': publishedAt!.toIso8601String(),

      'local_description': localDescription,
      'source_language_code': sourceLanguageCode,
      'craft_title': craftTitle,
      'craft_story': craftStory,
      'primary_material': primaryMaterial,
      'secondary_materials': secondaryMaterials,
      'craft_technique': craftTechnique,
      'hsn_tax_code': hsnTaxCode,
      'market_price_min': marketPriceMin,
      'market_price_max': marketPriceMax,

      'available_stock': availableStock,
      'length_cm': lengthCm,
      'width_cm': widthCm,
      'height_cm': heightCm,
      'weight_grams': weightGrams,
      'color': color,
      'care_instructions': careInstructions,
      'production_time_days': productionTimeDays,
      'artisan_location': artisanLocation,
      'tags': tags,

      'transcript': transcript,
      'translated_input': translatedInput,
      'ai_provider': aiProvider,
      'ai_confidence': aiConfidence,
      'ai_warnings': aiWarnings,
    };
  }

  static List<String> _stringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }

    if (value is String && value.trim().isNotEmpty) {
      return [value];
    }

    return [];
  }

  static int _intValue(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _nullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static double? _doubleValue(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static DateTime? _dateTime(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}