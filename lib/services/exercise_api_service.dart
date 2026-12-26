import 'dart:convert';
import 'package:http/http.dart' as http;

/// Model sederhana untuk gerakan latihan yang diambil dari API publik Wger.
class ApiExercise {
  final int id;
  final String name;
  final String category;
  final String description;
  final List<String> muscles;

  const ApiExercise({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.muscles,
  });
}

/// Mengambil katalog gerakan latihan dari API publik Wger.
class ExerciseApiService {
  static const String _baseUrl = 'https://wger.de';
  static const String _endpoint =
      '$_baseUrl/api/v2/exerciseinfo/?language=2&limit=25';

  Future<List<ApiExercise>> fetchExercises() async {
    final uri = Uri.parse(_endpoint);
    final response = await http.get(uri).timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data (HTTP ${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final results = decoded['results'] as List<dynamic>? ?? [];

    final exercises = <ApiExercise>[];
    for (final raw in results) {
      final item = raw as Map<String, dynamic>;
      final translations = item['translations'] as List<dynamic>? ?? [];

      // Ambil terjemahan bahasa Inggris (language == 2) jika tersedia.
      Map<String, dynamic>? chosenTranslation;
      for (final t in translations) {
        final map = t as Map<String, dynamic>;
        if (map['language'] == 2 &&
            (map['name'] as String? ?? '').trim().isNotEmpty) {
          chosenTranslation = map;
          break;
        }
      }
      chosenTranslation ??= translations.isNotEmpty
          ? translations.first as Map<String, dynamic>
          : null;

      final name = (chosenTranslation?['name'] as String? ?? '').trim();
      if (name.isEmpty) continue;

      final rawDesc =
          (chosenTranslation?['description'] as String? ?? '').trim();
      final cleanDesc = _stripHtml(rawDesc);

      final categoryMap = item['category'] as Map<String, dynamic>?;
      final categoryName = categoryMap?['name'] as String? ?? 'Umum';

      final muscleList = (item['muscles'] as List<dynamic>? ?? [])
          .map((m) {
            final mMap = m as Map<String, dynamic>;
            return (mMap['name_en'] as String?)?.isNotEmpty == true
                ? mMap['name_en'] as String
                : (mMap['name'] as String? ?? '');
          })
          .where((m) => m.isNotEmpty)
          .toList();

      exercises.add(
        ApiExercise(
          id: (item['id'] as num?)?.toInt() ?? 0,
          name: name,
          category: categoryName,
          description: cleanDesc.isNotEmpty
              ? cleanDesc
              : 'Gerakan latihan untuk melatih kelompok otot $categoryName.',
          muscles: muscleList,
        ),
      );
    }

    return exercises;
  }

  String _stripHtml(String htmlText) {
    return htmlText
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
