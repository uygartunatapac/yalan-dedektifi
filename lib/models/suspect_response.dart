import 'package:freezed_annotation/freezed_annotation.dart';

part 'suspect_response.freezed.dart';
part 'suspect_response.g.dart';

/// Gemini'nin döndüğü ham yanıt.
/// [topic] ve [confidence] Gemini tarafından üretilir.
/// [isLie] ve [stressLevel] artık GameEngine tarafından hesaplanır
/// ve GameState'te tutulur — bu modelde tutulmaz.
@freezed
class SuspectResponse with _$SuspectResponse {
  const factory SuspectResponse({
    required String message,
    required String expression,
    @Default('general') String topic,
    @Default(0.5) double confidence,
  }) = _SuspectResponse;

  factory SuspectResponse.fromJson(Map<String, dynamic> json) =>
      _$SuspectResponseFromJson(json);
}
