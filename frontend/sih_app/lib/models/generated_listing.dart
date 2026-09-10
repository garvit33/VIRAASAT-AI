class GeneratedListing {
  final String? craftTitle;
  final String? craftStory;
  final String? localDescription;
  final String? primaryMaterial;
  final List<String> secondaryMaterials;
  final String? craftTechnique;
  final String? category;

  final String? hsnTaxCode;

  final double? priceInr;
  final double? marketPriceMin;
  final double? marketPriceMax;

  final int? availableStock;

  final String? artisanLocation;

  final String? sourceLanguage;
  final String? transcript;
  final String? translatedInput;

  final String? aiProvider;
  final double? confidence;

  final List<String> tags;
  final List<String> warnings;

  const GeneratedListing({
    this.craftTitle,
    this.craftStory,
    this.localDescription,
    this.primaryMaterial,
    this.secondaryMaterials = const [],
    this.craftTechnique,
    this.category,
    this.hsnTaxCode,
    this.priceInr,
    this.marketPriceMin,
    this.marketPriceMax,
    this.availableStock,
    this.artisanLocation,
    this.sourceLanguage,
    this.transcript,
    this.translatedInput,
    this.aiProvider,
    this.confidence,
    this.tags = const [],
    this.warnings = const [],
  });

  factory GeneratedListing.fromJson(
    Map<String, dynamic> json,
  ) {
    return GeneratedListing(
      craftTitle: _string(json['craft_title']),
      craftStory: _string(json['craft_story']),
      localDescription:
          _string(json['local_description']),

      primaryMaterial:
          _string(json['primary_material']),

      secondaryMaterials:
          _strings(json['secondary_materials']),

      craftTechnique:
          _string(json['craft_technique']),

      category:
          _string(json['category']),

      hsnTaxCode:
          _string(json['hsn_tax_code']),

      priceInr:
          _number(json['price_inr']),

      marketPriceMin:
          _number(json['market_price_min']),

      marketPriceMax:
          _number(json['market_price_max']),

      availableStock:
          _int(json['available_stock']),

      artisanLocation:
          _string(json['artisan_location']),

      sourceLanguage:
          _string(json['source_language']),

      transcript:
          _string(json['transcript']),

      translatedInput:
          _string(json['translated_input']),

      aiProvider:
          _string(json['ai_provider']),

      confidence:
          _number(json['confidence']),

      tags:
          _strings(json['tags']),

      warnings:
          _strings(json['warnings']),
    );
  }

  static String? _string(Object? value) {
    if (value == null) return null;

    final result = value.toString().trim();

    return result.isEmpty ? null : result;
  }

  static double? _number(Object? value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value?.toString() ?? '',
    );
  }

  static int? _int(Object? value) {
    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value?.toString() ?? '',
    );
  }

  static List<String> _strings(Object? value) {
    if (value is List) {
      return value
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    final single = _string(value);

    return single == null ? const [] : [single];
  }
}