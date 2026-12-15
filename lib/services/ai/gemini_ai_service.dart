import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/constants/app_strings.dart';
import '../../domain/entities/analysis_result.dart';
import '../../domain/entities/ingredient.dart';
import '../../domain/entities/skin_type.dart';
import '../config/api_key_store.dart';
import 'ai_service.dart';

class ApiKeyMissingException implements Exception {
  final String message;
  const ApiKeyMissingException([this.message = AppStrings.errorApiKey]);
  @override
  String toString() => message;
}

class AiServiceException implements Exception {
  final String message;
  const AiServiceException(this.message);
  @override
  String toString() => message;
}

/// Google Gemini AI provider implementation.
///
/// Uses Gemini 2.5 Flash (free tier) via REST API.
/// API key is loaded from [ApiKeyStore] (saved local key or `--dart-define=GEMINI_API_KEY=...`).
class GeminiAIService implements AIService {
  static const String _model = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.8-flash',
  );

  static String get _baseUrl =>
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';

  static const Duration _timeout = Duration(seconds: 30);

  final ApiKeyStore _keyStore;

  GeminiAIService({ApiKeyStore? keyStore})
      : _keyStore = keyStore ?? ApiKeyStore();

  @override
  bool get isAvailable => _keyStore.hasCompileTimeKey;

  @override
  String get providerName => 'Gemini ($_model)';

  @override
  Future<AnalysisResult> analyzeIngredients({
    required List<String> ingredients,
    required SkinType skinType,
    List<Ingredient> datasetContext = const [],
  }) async {
    final apiKey = await _keyStore.getApiKey();
    if (apiKey.isEmpty) {
      throw const ApiKeyMissingException(AppStrings.errorApiKey);
    }

    final prompt = _buildPrompt(
      ingredients: ingredients,
      skinType: skinType,
      datasetContext: datasetContext,
    );
    final requestBody = _buildRequestBody(prompt);

    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl?key=$apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(_timeout);

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const ApiKeyMissingException(AppStrings.errorInvalidApiKey);
      }
      if (response.statusCode == 429) {
        throw const AiServiceException(AppStrings.errorQuotaExceeded);
      }
      if (response.statusCode != 200) {
        throw const AiServiceException(AppStrings.errorUnavailable);
      }

      return _parseResponse(response.body);
    } on TimeoutException {
      throw const AiServiceException(AppStrings.errorTimeout);
    } on SocketException {
      throw const AiServiceException(AppStrings.errorNoInternet);
    } on ApiKeyMissingException {
      rethrow;
    } on AiServiceException {
      rethrow;
    } catch (_) {
      throw const AiServiceException(AppStrings.errorUnavailable);
    }
  }

  String _buildPrompt({
    required List<String> ingredients,
    required SkinType skinType,
    List<Ingredient> datasetContext = const [],
  }) {
    final ingredientList = ingredients.map((i) => '"$i"').join(', ');
    final verifiedFacts = datasetContext
        .where((e) => e.hasOfficialRecord)
        .map((e) => {
              'inci': e.inciName ?? e.name,
              'functions': e.ingredientFunction,
              'documented_benefits': e.documentedBenefits,
              'safety_information': e.safetyInformation,
              'usage_restrictions': e.usageRestrictions,
              'evidence_reference': e.evidenceReference,
            })
        .toList();
    final factsJson = verifiedFacts.isNotEmpty
        ? jsonEncode(verifiedFacts)
        : 'Tidak ada kecocokan langsung di dataset lokal.';

    return '''
Kamu adalah asisten edukasi skincare yang mengolah dan menjelaskan informasi bahan berdasarkan dataset resmi (European Commission CosIng, CIR, dan SCCS) untuk pengguna awam.

PERAN & ATURAN PENTING:
- Gunakan DATA REFERENSI RESMI di bawah sebagai sumber utama fakta. JANGAN mengarang manfaat, regulasi, atau klaim ilmiah di luar data referensi.
- JANGAN memberikan diagnosis medis dan jangan mengklaim produk 100% aman atau menyembuhkan penyakit kulit.
- Setiap bahan HANYA BOLEH muncul SATU KALI di `flagged_ingredients` dan SATU KALI di `beneficial_ingredients`. Jika satu bahan memiliki beberapa alasan perhatian, gabungkan dalam satu penjelasan.
- Gunakan bahasa Indonesia yang natural, sederhana, dan mudah dipahami orang awam (hindari istilah teknis seperti "humektan", "pelarut", "emollient", atau "chelating agent" tanpa penjelasan sehari-hari, dan hindari gaya laporan laboratorium).
- Untuk setiap bahan di `beneficial_ingredients`, tulis 2–3 kalimat yang menjelaskan: bahan ini berguna untuk apa, apa manfaatnya bagi kulit, dan mengapa bahan ini bekerja demikian (berdasarkan referensi).
- Untuk setiap bahan di `flagged_ingredients`, tulis 2–3 kalimat pada `reason` yang menjelaskan mengapa perlu diperhatikan, kemungkinan efeknya pada kulit, dan kapan pengguna perlu lebih berhati-hati.
- Kembalikan HANYA JSON valid sesuai skema di bawah.

Jenis kulit: ${skinType.value} (${skinType.label})
Daftar bahan terdeteksi: [$ingredientList]
Data referensi resmi (CosIng / CIR / SCCS): $factsJson

Kembalikan JSON persis sesuai skema ini:
{
  "overall_status": "safe|warning|caution",
  "summary": "Satu kalimat ringkasan singkat dalam bahasa Indonesia yang natural.",
  "flagged_ingredients": [
    {
      "name": "Nama Bahan Unik",
      "risk": "Ringkasan singkat",
      "reason": "Penjelasan 2-3 kalimat yang natural dalam bahasa Indonesia."
    }
  ],
  "beneficial_ingredients": [
    {
      "name": "Nama Bahan Unik",
      "function": "",
      "benefit": "Penjelasan 2-3 kalimat yang natural tentang kegunaan, manfaat bagi kulit, dan cara kerjanya berdasarkan dataset.",
      "evidence_reference": "CosIng / CIR / SCCS"
    }
  ],
  "warnings": ["Catatan singkat opsional dalam bahasa Indonesia yang natural"],
  "confidence": 0.85
}

Kembalikan hanya objek JSON. Tanpa markdown, tanpa blok kode, tanpa teks tambahan.
''';
  }

  Map<String, dynamic> _buildRequestBody(String prompt) {
    return {
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.2,
        'maxOutputTokens': 1024,
        'responseMimeType': 'application/json',
      },
      'safetySettings': [
        {
          'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
          'threshold': 'BLOCK_NONE',
        }
      ],
    };
  }

  AnalysisResult _parseResponse(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        throw const AiServiceException(AppStrings.errorInvalidResponse);
      }

      final content = candidates[0]['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) {
        throw const AiServiceException(AppStrings.errorInvalidResponse);
      }

      final text = parts[0]['text'] as String? ?? '';
      final cleaned = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final result = jsonDecode(cleaned) as Map<String, dynamic>;
      if (!result.containsKey('overall_status') ||
          !result.containsKey('summary')) {
        throw const AiServiceException(AppStrings.errorInvalidResponse);
      }
      return AnalysisResult.fromJson(result);
    } on AiServiceException {
      rethrow;
    } catch (_) {
      throw const AiServiceException(AppStrings.errorInvalidResponse);
    }
  }
}
