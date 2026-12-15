import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/entities/ingredient.dart';

/// Abstraction for ingredient knowledge sources.
///
/// Backed by official European Commission CosIng, CIR, and SCCS data.
abstract class IngredientKnowledgeDataSource {
  Future<List<Ingredient>> loadAll();
  Future<Ingredient?> findByName(String normalizedName);
}

class LocalJsonIngredientKnowledgeDataSource
    implements IngredientKnowledgeDataSource {
  static const String _assetPath = 'assets/data/ingredients_knowledge.json';
  List<Ingredient>? _cache;
  Map<String, Ingredient>? _index;

  static const Map<String, String> _inciAliases = {
    'water': 'aqua',
    'purified water': 'aqua',
    'fragrance': 'parfum',
    'mineral oil': 'paraffinum liquidum',
    'vitamin b3': 'niacinamide',
    'nicotinamide': 'niacinamide',
    'vitamin e': 'tocopherol',
    'vitamin c': 'ascorbic acid',
    'l-ascorbic acid': 'ascorbic acid',
    'provitamin b5': 'panthenol',
    'd-panthenol': 'panthenol',
    'vitamin a': 'retinol',
    'bha': 'salicylic acid',
    'shea butter': 'butyrospermum parkii butter',
    'jojoba oil': 'simmondsia chinensis seed oil',
    'aloe vera': 'aloe barbadensis leaf juice',
    'green tea extract': 'camellia sinensis leaf extract',
    'sls': 'sodium lauryl sulfate',
    'sles': 'sodium laureth sulfate',
  };

  @override
  Future<List<Ingredient>> loadAll() async {
    if (_cache != null) return _cache!;
    try {
      final raw = await rootBundle.loadString(_assetPath);
      final list = jsonDecode(raw) as List<dynamic>;
      _cache = list
          .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
          .toList();
      _index = <String, Ingredient>{};
      for (final item in _cache!) {
        _index![item.normalizedName.toLowerCase()] = item;
        _index![item.name.toLowerCase()] = item;
        if (item.inciName != null) {
          _index![item.inciName!.toLowerCase()] = item;
        }
      }
      return _cache!;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<Ingredient?> findByName(String normalizedName) async {
    await loadAll();
    if (_index == null) return null;
    final cleaned = normalizedName.toLowerCase().trim();
    final direct = _index![cleaned];
    if (direct != null) return direct;

    final aliased = _inciAliases[cleaned];
    if (aliased != null) {
      return _index![aliased];
    }
    return null;
  }
}
