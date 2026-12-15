import '../../domain/entities/analysis_result.dart';
import '../../domain/entities/ingredient.dart';

/// Translates official CosIng / CIR / SCCS ingredient records into
/// natural, easy-to-understand Indonesian explanations for everyday users.
class IngredientExplainer {
  IngredientExplainer._();

  static const Map<String, String> _functionPlainIndonesian = {
    'HUMECTANT':
        'menarik dan menahan air di lapisan atas kulit agar kelembapannya tetap terjaga',
    'MOISTURISING':
        'menambah dan mempertahankan kadar air sehingga kulit terasa lebih lembut dan kenyal',
    'SKIN CONDITIONING':
        'merawat permukaan kulit agar terasa lebih halus, lembut, dan nyaman',
    'EMOLLIENT':
        'melembutkan serta menghaluskan tekstur kulit yang terasa kasar atau kering',
    'SKIN PROTECTING':
        'membentuk lapisan pelindung tipis agar kulit tidak mudah kehilangan kelembapan',
    'ANTIOXIDANT':
        'membantu melindungi kulit dan formula produk dari paparan radikal bebas',
    'KERATOLYTIC':
        'membantu meluruhkan sel kulit mati secara bertahap agar pori-pori lebih bersih',
    'SMOOTHING':
        'membantu meratakan tekstur permukaan kulit agar terasa lebih halus',
    'SOOTHING':
        'membantu menenangkan kulit yang terasa kurang nyaman atau mudah kemerahan',
    'SOLVENT':
        'melarutkan dan mencampurkan bahan-bahan lain agar formula produk merata saat digunakan',
    'PRESERVATIVE':
        'menjaga produk tetap higienis dan mencegah pertumbuhan bakteri atau jamur selama penyimpanan',
    'CHELATING':
        'menjaga kestabilan formula dengan mengikat ion logam agar produk tidak mudah rusak',
    'SURFACTANT':
        'membantu mengangkat kotoran, minyak berlebih, dan sisa produk dari permukaan kulit',
    'CLEANSING':
        'membantu membersihkan minyak dan kotoran yang menempel pada kulit',
    'EMULSIFYING':
        'menyatukan komponen air dan minyak dalam produk agar teksturnya tetap stabil',
    'VISCOSITY CONTROLLING':
        'mengatur kekentalan tekstur produk agar nyaman dan mudah diratakan di kulit',
    'BUFFERING':
        'menjaga tingkat keasaman (pH) produk agar tetap sesuai dan nyaman untuk kulit',
    'UV FILTER':
        'membantu menyaring atau memantulkan paparan sinar ultraviolet (UV) matahari',
    'UV ABSORBER':
        'membantu menyerap sinar UV untuk melindungi kulit atau menjaga stabilitas formula',
    'ANTISTATIC':
        'membantu mengurangi rasa kaku atau muatan statis pada rambut dan permukaan kulit',
    'ASTRINGENT':
        'membantu mengurangi kesan minyak berlebih pada permukaan kulit',
    'MASKING':
        'membantu menyamarkan aroma alami dari bahan baku lain di dalam produk',
    'PERFUMING':
        'memberikan aroma tertentu pada produk perawatan kulit',
    'ANTIDANDRUFF':
        'membantu mengurangi ketombe dan menjaga kenyamanan kulit kepala',
  };

  /// Builds a 2–3 sentence plain-Indonesian benefit summary for a positive ingredient.
  static String buildBenefitSummary(Ingredient ing) {
    final name = ing.name;
    final benefits = ing.documentedBenefits;

    if (benefits != null && benefits.isNotEmpty) {
      final joined = benefits.map((b) => _ensurePeriod(b)).join(' ');
      final compat = ing.skinCompatibility;
      if (compat != null && compat.isNotEmpty && benefits.length < 2) {
        return '$joined ${_ensurePeriod(compat)}';
      }
      return joined;
    }

    final plainFuncs = _mapFunctionsToPlainText(ing.ingredientFunction);
    if (plainFuncs.isEmpty) {
      return '';
    }

    final primary = plainFuncs.first;
    if (plainFuncs.length == 1) {
      return '$name berperan untuk $primary. '
          'Dengan fungsi tersebut, bahan ini membantu menjaga kenyamanan serta kondisi kulit saat produk digunakan secara rutin sesuai kebutuhan.';
    }

    final secondary = plainFuncs[1];
    return '$name berperan untuk $primary, sekaligus membantu $secondary. '
        'Kombinasi peran ini membuat formula produk bekerja lebih efektif dalam merawat dan menjaga kondisi kulit.';
  }

  /// Combines CosIng functions and description into one plain-Indonesian section ("Fungsi Bahan").
  static String buildFunctionExplanation(
    Ingredient? ing, {
    String? fallbackBenefit,
  }) {
    if (ing == null) {
      return fallbackBenefit?.trim().isNotEmpty == true
          ? _ensurePeriod(fallbackBenefit!)
          : 'Bahan ini digunakan untuk mendukung kerja formula produk saat diaplikasikan pada kulit.';
    }

    final plainFuncs = _mapFunctionsToPlainText(ing.ingredientFunction);
    final hasBenefits =
        ing.documentedBenefits != null && ing.documentedBenefits!.isNotEmpty;

    if (plainFuncs.isNotEmpty) {
      final first = plainFuncs.first;
      final second = plainFuncs.length > 1 ? plainFuncs[1] : null;
      final base = second != null
          ? 'Bahan ini berfungsi untuk $first, serta membantu $second.'
          : 'Bahan ini berfungsi untuk $first.';

      if (hasBenefits) {
        final benefitNote = _ensurePeriod(ing.documentedBenefits!.first);
        return '$base $benefitNote';
      }

      return '$base Peran ini membantu produk bekerja sesuai tujuan perawatannya ketika digunakan pada kulit.';
    }

    if (hasBenefits) {
      return ing.documentedBenefits!.map(_ensurePeriod).join(' ');
    }

    if (fallbackBenefit != null && fallbackBenefit.trim().isNotEmpty) {
      return _ensurePeriod(fallbackBenefit);
    }

    return 'Bahan ini berperan mendukung tekstur dan kestabilan formula produk agar nyaman digunakan pada kulit.';
  }

  /// Builds a 2–3 sentence plain-Indonesian explanation for "Perhatian".
  /// Returns null if there is no verified concern or restriction.
  static String? buildAttentionExplanation({
    FlaggedIngredient? flagged,
    Ingredient? knowledge,
  }) {
    final parts = <String>[];

    final reason = flagged?.reason.trim();
    if (reason != null && reason.isNotEmpty) {
      parts.add(_ensurePeriod(_stripRedundantLabel(reason)));
    } else if (knowledge != null && knowledge.potentialRisks.isNotEmpty) {
      final risks = knowledge.potentialRisks
          .map((r) => r.trim())
          .where((r) => r.isNotEmpty)
          .toList();
      if (risks.isNotEmpty) {
        parts.add(
            'Bahan ini perlu diperhatikan karena ${risks.join(' dan ').toLowerCase()}.');
      }
    }

    final restrictions = knowledge?.usageRestrictions?.trim();
    if (restrictions != null && restrictions.isNotEmpty) {
      parts.add(
          'Penggunaannya juga memiliki batas konsentrasi dan ketentuan pemakaian tertentu agar tetap nyaman dan aman bagi kulit.');
    }

    if (parts.isEmpty) {
      return null;
    }

    if (parts.length == 1) {
      parts.add(
          'Jika kamu memiliki kulit yang mudah bereaksi atau sedang mengalami iritasi, sebaiknya perhatikan respons kulit setelah pemakaian awal atau lakukan uji coba di area kecil terlebih dahulu.');
    }

    return parts.join(' ');
  }

  /// Builds a 2–3 sentence plain-Indonesian explanation for "Kecocokan Kulit".
  static String? buildCompatibilityExplanation(Ingredient? ing) {
    if (ing == null) return null;
    final rawCompat =
        (ing.skinCompatibility ?? ing.compatibility)?.trim() ?? '';
    final types = ing.skinTypes;

    if (rawCompat.isEmpty && types.isEmpty) {
      return null;
    }

    final sentences = <String>[];
    if (rawCompat.isNotEmpty) {
      // Avoid absolute "cocok untuk semua orang" phrasing
      final softened = rawCompat.replaceAll(
        RegExp(r'cocok untuk semua jenis kulit', caseSensitive: false),
        'umumnya dapat ditoleransi oleh berbagai jenis kulit',
      );
      sentences.add(_ensurePeriod(softened));
    } else {
      sentences.add(
          'Kandungan ini paling sering digunakan pada tipe kulit ${_formatSkinTypes(types)} sesuai kebutuhan formulanya.');
    }

    if (ing.potentialRisks.isNotEmpty) {
      sentences.add(
          'Meski demikian, pemilik kulit sensitif atau kering tetap perlu memperhatikan konsentrasi produk serta kondisi kulit sebelum pemakaian rutin.');
    } else {
      sentences.add(
          'Karena respons kulit setiap orang bisa berbeda, tetap perhatikan kenyamanan kulit saat pertama kali mencoba produk baru.');
    }

    return sentences.join(' ');
  }

  static List<String> _mapFunctionsToPlainText(List<String> functions) {
    final mapped = <String>[];
    for (final raw in functions) {
      final key = raw.trim().toUpperCase();
      final text = _functionPlainIndonesian[key];
      if (text != null && !mapped.contains(text)) {
        mapped.add(text);
      }
    }
    return mapped;
  }

  static String _stripRedundantLabel(String text) {
    return text
        .replaceFirst(
          RegExp(r'^perlu diperhatikan[:\s-]*', caseSensitive: false),
          '',
        )
        .trim();
  }

  static String _formatSkinTypes(List<String> types) {
    const labels = {
      'oily': 'berminyak',
      'dry': 'kering',
      'combination': 'kombinasi',
      'sensitive': 'sensitif',
      'normal': 'normal',
    };
    return types.map((t) => labels[t.toLowerCase()] ?? t).join(', ');
  }

  static String _ensurePeriod(String text) {
    final t = text.trim();
    if (t.isEmpty) return t;
    if (t.endsWith('.') || t.endsWith('!') || t.endsWith('?')) return t;
    return '$t.';
  }
}
