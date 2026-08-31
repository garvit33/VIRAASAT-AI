
abstract class AIService {
  Future<String> generateProductDescription({
    required String productName,
    required String artisanDescription,
    required String language,
  });
}