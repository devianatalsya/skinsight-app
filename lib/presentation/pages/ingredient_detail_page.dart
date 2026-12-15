import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/ingredient_explainer.dart';
import '../../domain/entities/analysis_result.dart';
import '../../domain/entities/ingredient.dart';
import '../../services/service_locator.dart';
import '../widgets/shared_widgets.dart';

class IngredientDetailPage extends StatefulWidget {
  final FlaggedIngredient? flaggedIngredient;
  final BeneficialIngredient? beneficialIngredient;
  final Ingredient? ingredient;

  const IngredientDetailPage({
    super.key,
    this.flaggedIngredient,
    this.beneficialIngredient,
    this.ingredient,
  });

  @override
  State<IngredientDetailPage> createState() => _IngredientDetailPageState();
}

class _IngredientDetailPageState extends State<IngredientDetailPage> {
  Ingredient? _knowledge;

  String get _displayName =>
      widget.flaggedIngredient?.name ??
      widget.beneficialIngredient?.name ??
      widget.ingredient?.name ??
      '';

  @override
  void initState() {
    super.initState();
    _knowledge = widget.ingredient;
    _loadKnowledge();
  }

  Future<void> _loadKnowledge() async {
    final name = _displayName;
    if (name.isEmpty) return;
    final info =
        await ServiceLocator.ingredientRepository.getIngredientInfo(name);
    if (mounted && info != null) {
      setState(() => _knowledge = info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final attentionText = IngredientExplainer.buildAttentionExplanation(
      flagged: widget.flaggedIngredient,
      knowledge: _knowledge,
    );
    final functionText = IngredientExplainer.buildFunctionExplanation(
      _knowledge,
      fallbackBenefit: widget.beneficialIngredient?.benefitSummary,
    );
    final compatibilityText =
        IngredientExplainer.buildCompatibilityExplanation(_knowledge);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppStrings.ingredientDetailTitle,
          style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RevealOnAppear(
              child: Text(
                _displayName,
                style: GoogleFonts.outfit(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText,
                  letterSpacing: -0.8,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (attentionText != null) ...[
              RevealOnAppear(
                delay: const Duration(milliseconds: 100),
                child: _DetailCard(
                  label: AppStrings.attentionTitle,
                  value: attentionText,
                  icon: Icons.warning_amber_outlined,
                  color: const Color(0xFFFFECE8),
                ),
              ),
              const SizedBox(height: 12),
            ],
            RevealOnAppear(
              delay: const Duration(milliseconds: 150),
              child: _DetailCard(
                label: AppStrings.ingredientFunctionTitle,
                value: functionText,
                icon: Icons.spa_outlined,
                color: AppColors.lavender,
              ),
            ),
            if (compatibilityText != null) ...[
              const SizedBox(height: 12),
              RevealOnAppear(
                delay: const Duration(milliseconds: 200),
                child: _DetailCard(
                  label: AppStrings.skinCompatibility,
                  value: compatibilityText,
                  icon: Icons.face_outlined,
                  color: AppColors.sage,
                ),
              ),
            ],
            const SizedBox(height: 24),
            RevealOnAppear(
              delay: const Duration(milliseconds: 250),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.noteLabel,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.medicalDisclaimer,
                    style: GoogleFonts.outfit(
                      fontSize: 13.5,
                      color: AppColors.mutedText,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _DetailCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.mutedText),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 15,
              color: AppColors.darkText,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
