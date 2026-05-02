class ApiConstants {
  ApiConstants._();

  static const String geminiApiKey = String.fromEnvironment(
    'GEMINI_KEY',
    defaultValue: 'BURAYA_ANAHTAR_GELECEK',
  );

  static const String appVersion = '1.0.0';
}
