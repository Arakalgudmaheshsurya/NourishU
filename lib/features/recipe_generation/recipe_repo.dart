import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nourishu_ai/features/recipe_generation/models/recipe_response.dart';

class GeminiRecipeRepository {
  GeminiRecipeRepository(this._dio, {required this.apiKey});

  final Dio _dio;
  final String apiKey; // Inject safely (env/secure storage); don't hardcode.

  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  /// Calls Gemini with the given [prompt] and attempts to parse the returned
  /// text payload into your Recipe API model.
  Future<RecipeApiResponse> generateRecipes({required String prompt}) async {
    final payload = {
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
    };

    final res = await _dio.post(
      _endpoint,
      options: Options(
        headers: {'x-goog-api-key': apiKey, 'Content-Type': 'application/json'},
      ),
      data: jsonEncode(payload),
    );

    // Gemini generateContent returns { candidates: [ { content: { parts: [ {text: "..."} ] } } ] }
    final data = res.data is String ? jsonDecode(res.data) : res.data;
    final candidates = data['candidates'] as List?;
    final content = (candidates != null && candidates.isNotEmpty)
        ? candidates.first['content']
        : null;
    final parts = content != null ? content['parts'] as List? : null;
    final text = (parts != null && parts.isNotEmpty)
        ? parts.first['text']
        : null;

    if (text == null || (text is String && text.trim().isEmpty)) {
      // Build a failure model
      return RecipeFailureResponse(
        status: ApiStatus.failure,
        failures: const [
          'Model returned no text. Ensure the prompt asks for raw JSON and no prose.',
        ],
        units: Units.unknown,
      );
    }

    // The model is instructed to return a SINGLE JSON OBJECT string. Parse it.
    try {
      final decoded = jsonDecode(text as String);
      final parsed = parseRecipeApiResponse(decoded);
      return parsed;
    } catch (e) {
      // Try to salvage by extracting a code block if present
      final sanitized = _extractJson(text.toString());
      try {
        final decoded = jsonDecode(sanitized);
        final parsed = parseRecipeApiResponse(decoded);
        return parsed;
      } catch (_) {
        return RecipeFailureResponse(
          status: ApiStatus.failure,
          failures: [
            'Unable to parse model output as JSON.',
            'Raw snippet: ${text.toString().substring(0, text.toString().length.clamp(0, 200))}...',
          ],
          units: Units.unknown,
        );
      }
    }
  }

  // Extracts first {...} JSON object from a noisy string.
  static String _extractJson(String src) {
    final start = src.indexOf('{');
    final end = src.lastIndexOf('}');
    if (start >= 0 && end >= 0 && end > start) {
      return src.substring(start, end + 1);
    }
    return src; // best-effort
  }
}
