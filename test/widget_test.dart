import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:softly/core/constants/app_strings.dart';
import 'package:softly/core/utils/ingredient_explainer.dart';
import 'package:softly/data/datasources/ingredient_knowledge_datasource.dart';
import 'package:softly/data/repositories/history_repository.dart';
import 'package:softly/data/models/scan_record.dart';
import 'package:softly/domain/entities/analysis_result.dart';
import 'package:softly/domain/entities/ingredient.dart';
import 'package:softly/domain/entities/skin_type.dart';
import 'package:softly/main.dart';
import 'package:softly/presentation/controllers/scan_controller.dart';
import 'package:softly/presentation/pages/ingredient_detail_page.dart';
import 'package:softly/presentation/pages/result_page.dart';
import 'package:softly/presentation/widgets/floating_nav_bar.dart';
import 'package:softly/services/ai/ai_service.dart';
import 'package:softly/services/ai/gemini_ai_service.dart';
import 'package:softly/services/ai/mock_ai_service.dart';
import 'package:softly/services/ocr/ocr_service.dart';

class _FailingOcrService implements OcrService {
  @override
  bool get isAvailable => true;

  @override
  String get providerName => 'Failing OCR';

  @override
  Future<String> extractText(String imagePath) async {
    throw const AiServiceException(AppStrings.errorCantRead);
  }
}

class _MissingKeyAiService implements AIService {
  @override
  bool get isAvailable => false;

  @override
  String get providerName => 'Missing Key AI';

  @override
  Future<AnalysisResult> analyzeIngredients({
    required List<String> ingredients,
    required SkinType skinType,
    List<Ingredient> datasetContext = const [],
  }) async {
    throw const ApiKeyMissingException(AppStrings.errorApiKey);
  }
}

class _InMemoryHistoryRepo implements HistoryRepository {
  final List<ScanRecord> _items = [];

  @override
  Future<void> clearHistory() async => _items.clear();

  @override
  Future<void> deleteRecord(String id) async =>
      _items.removeWhere((e) => e.id == id);

  @override
  Future<List<ScanRecord>> getHistory() async => _items;

  @override
  Future<void> saveRecord({
    required String productLabel,
    required SkinType skinType,
    required AnalysisResult result,
    String? imagePath,
  }) async {}
}

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SoftlyApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.bySemanticsLabel(AppStrings.appName), findsOneWidget);
  });

  test('IngredientNormalizer splits and cleans Indonesian/English OCR text', () {
    const raw = 'Komposisi: Water, niacinamide; Alcohol Denat.\nFragrance';
    final result = IngredientNormalizer.normalize(raw);
    expect(result, ['Water', 'Niacinamide', 'Alcohol Denat.', 'Fragrance']);
  });

  test('MockAIService flags sensitive skin irritants in Indonesian', () async {
    final service = MockAIService();
    final result = await service.analyzeIngredients(
      ingredients: ['Water', 'Niacinamide', 'Alcohol Denat.', 'Fragrance'],
      skinType: SkinType.sensitive,
    );
    expect(result.overallStatus, OverallStatus.warning);
    expect(result.flaggedIngredients.length, 2);
    expect(result.overallStatus.label, 'Waspada');
  });

  test('ScanController surfaces error state when OCR fails without fake result',
      () async {
    final controller = ScanController(
      aiService: MockAIService(),
      ocrService: _FailingOcrService(),
      historyRepository: _InMemoryHistoryRepo(),
    );
    controller.setImagePath('dummy.jpg');
    await controller.analyze();

    expect(controller.state, ScanState.error);
    expect(controller.result, isNull);
    expect(controller.errorMessage, AppStrings.errorCantRead);
  });

  test('ScanController flags API key error when key is missing', () async {
    final controller = ScanController(
      aiService: _MissingKeyAiService(),
      ocrService: MockOcrService(),
      historyRepository: _InMemoryHistoryRepo(),
    );
    controller.setImagePath('dummy.jpg');
    await controller.analyze();

    expect(controller.state, ScanState.error);
    expect(controller.isApiKeyError, isTrue);
    expect(controller.result, isNull);
  });

  test('AnalysisResult.fromJson parses structured response safely', () {
    final json = {
      'overall_status': 'warning',
      'summary': 'Perlu diperhatikan untuk kulit sensitif.',
      'flagged_ingredients': [
        {
          'name': 'Alcohol Denat.',
          'risk': 'Berpotensi mengiritasi',
          'reason': 'Dapat terasa mengiritasi pada kulit sensitif.',
        }
      ],
      'warnings': ['Bukan diagnosis medis.'],
      'confidence': 0.9,
    };

    final parsed = AnalysisResult.fromJson(json);
    expect(parsed.overallStatus, OverallStatus.warning);
    expect(parsed.flaggedIngredients.first.name, 'Alcohol Denat.');
    expect(parsed.confidence, 0.9);
  });

  testWidgets('FloatingNavBar renders icons only without text or coral logo',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FloatingNavBar(
            currentIndex: 0,
            onTap: (_) {},
          ),
        ),
      ),
    );

    expect(find.byType(Text), findsNothing);
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.document_scanner_outlined), findsOneWidget);
    expect(find.byIcon(Icons.history_outlined), findsOneWidget);
    expect(find.byIcon(Icons.help_outline_rounded), findsOneWidget);
  });

  test('Official CosIng/CIR/SCCS dataset loads key skincare ingredients',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final ds = LocalJsonIngredientKnowledgeDataSource();
    final niacinamide = await ds.findByName('Niacinamide');
    final hyaluronic = await ds.findByName('Hyaluronic Acid');
    final ceramide = await ds.findByName('Ceramide NP');
    final salicylic = await ds.findByName('Salicylic Acid');

    expect(niacinamide, isNotNull);
    expect(niacinamide!.inciName, 'NIACINAMIDE');
    expect(niacinamide.casNumber, '98-92-0');
    expect(niacinamide.documentedBenefits, isNotEmpty);
    expect(niacinamide.evidenceReference, contains('CIR'));

    expect(hyaluronic, isNotNull);
    expect(hyaluronic!.ingredientFunction, contains('HUMECTANT'));

    expect(ceramide, isNotNull);
    expect(ceramide!.documentedBenefits, isNotEmpty);

    expect(salicylic, isNotNull);
    expect(salicylic!.usageRestrictions, contains('Annex III'));
    expect(salicylic.evidenceReference, contains('SCCS'));
  });

  test('AnalysisResult.fromJson parses beneficial_ingredients', () {
    final json = {
      'overall_status': 'safe',
      'summary': 'Komposisi mengandung bahan pelembap.',
      'flagged_ingredients': [],
      'beneficial_ingredients': [
        {
          'name': 'Niacinamide',
          'function': 'Pendukung Barrier',
          'benefit': 'Membantu menjaga kelembutan kulit.',
          'evidence_reference': 'CIR 2005',
        }
      ],
      'warnings': [],
      'confidence': 0.9,
    };

    final parsed = AnalysisResult.fromJson(json);
    expect(parsed.beneficialIngredients.length, 1);
    expect(parsed.beneficialIngredients.first.name, 'Niacinamide');
    expect(parsed.beneficialIngredients.first.functionLabel, 'Pendukung Barrier');
  });

  testWidgets('ResultPage deduplicates flagged ingredients and hides tech tags',
      (WidgetTester tester) async {
    final result = AnalysisResult(
      overallStatus: OverallStatus.caution,
      summary: 'Produk mengandung pewangi yang perlu diperhatikan.',
      flaggedIngredients: const [
        FlaggedIngredient(
          name: 'Fragrance',
          risk: 'Perlu diperhatikan',
          reason: 'Dapat memicu reaksi pada kulit sensitif.',
        ),
        FlaggedIngredient(
          name: 'Fragrance',
          risk: 'Perlu diperhatikan',
          reason: 'Sebaiknya dihindari jika kulit sedang iritasi.',
        ),
      ],
      beneficialIngredients: const [
        BeneficialIngredient(
          name: 'Hyaluronic Acid',
          functionLabel: 'Humektan',
          benefitSummary:
              'Hyaluronic Acid membantu kulit mempertahankan kelembapan sehingga kulit terasa lebih lembut. '
              'Kandungan ini bekerja dengan menarik dan menahan air di lapisan kulit.',
        ),
      ],
      warnings: const ['Gunakan pada area kecil terlebih dahulu.'],
      analyzedAt: DateTime(2026, 1, 1),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ResultPage(
          result: result,
          skinType: SkinType.sensitive,
          rawIngredients: const ['Fragrance', 'Hyaluronic Acid'],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // Fragrance appears only once
    expect(find.text('Fragrance'), findsOneWidget);
    // Technical green badge "Humektan" is not rendered
    expect(find.text('Humektan'), findsNothing);
    // Plain-text note is rendered
    expect(
      find.textContaining('Catatan: Gunakan pada area kecil terlebih dahulu.'),
      findsOneWidget,
    );
  });

  testWidgets(
      'IngredientDetailPage shows simplified sections and hides INCI/CAS/metadata',
      (WidgetTester tester) async {
    const ing = Ingredient(
      name: 'Salicylic Acid',
      normalizedName: 'salicylic acid',
      inciName: 'SALICYLIC ACID',
      casNumber: '69-72-7',
      ingredientFunction: ['KERATOLYTIC', 'SKIN CONDITIONING'],
      documentedBenefits: [
        'Membantu mengangkat sel kulit mati dan membersihkan pori-pori yang tersumbat.'
      ],
      skinCompatibility: 'Sering digunakan pada kulit berminyak dan kombinasi.',
      usageRestrictions: 'Annex III Ref 98 max 2.0%',
      sourceOrganization: 'European Commission (CosIng)',
      evidenceReference: 'CosIng Ref No: 37595',
      potentialRisks: ['membuat kulit kering'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: IngredientDetailPage(
          flaggedIngredient: FlaggedIngredient(
            name: 'Salicylic Acid',
            risk: 'Perlu diperhatikan',
            reason: 'Dapat membuat kulit terasa kering jika digunakan terlalu sering.',
          ),
          ingredient: ing,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Perhatian'), findsOneWidget);
    expect(find.text('Fungsi Bahan'), findsOneWidget);
    expect(find.text('Kecocokan Kulit'), findsOneWidget);
    expect(find.text('Catatan'), findsOneWidget);

    // Removed technical labels/metadata
    expect(find.text('Potensi perhatian'), findsNothing);
    expect(find.text('Perlu diperhatikan'), findsNothing);
    expect(find.textContaining('69-72-7'), findsNothing);
    expect(find.textContaining('CosIng Ref No'), findsNothing);
    expect(find.textContaining('European Commission'), findsNothing);
  });

  test('IngredientExplainer translates technical CosIng functions into plain Indonesian', () {
    const ing = Ingredient(
      name: 'Glycerin',
      normalizedName: 'glycerin',
      ingredientFunction: ['HUMECTANT', 'SKIN PROTECTING'],
    );
    final summary = IngredientExplainer.buildBenefitSummary(ing);
    expect(summary, contains('menarik dan menahan air'));
    expect(summary, isNot(contains('HUMECTANT')));
  });
}
