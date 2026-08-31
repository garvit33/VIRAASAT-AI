abstract class SpeechService {
  Future<String> transcribe({
    required String languageCode,
  });
}