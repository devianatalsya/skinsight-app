class Ingredient {
  final String name;
  final String normalizedName;
  final String? inciName;
  final String? cosingRefNo;
  final String? casNumber;
  final List<String> ingredientFunction;
  final String? ingredientDescription;
  final List<String>? documentedBenefits;
  final String? skinCompatibility;
  final String? safetyInformation;
  final String? usageRestrictions;
  final String? sourceOrganization;
  final String? sourceUrl;
  final String? evidenceReference;

  // Legacy / UI convenience fields
  final String? category;
  final List<String> potentialRisks;
  final List<String> skinTypes;
  final String? compatibility;
  final String? whyItMatters;
  final String? source;

  const Ingredient({
    required this.name,
    required this.normalizedName,
    this.inciName,
    this.cosingRefNo,
    this.casNumber,
    this.ingredientFunction = const [],
    this.ingredientDescription,
    this.documentedBenefits,
    this.skinCompatibility,
    this.safetyInformation,
    this.usageRestrictions,
    this.sourceOrganization,
    this.sourceUrl,
    this.evidenceReference,
    this.category,
    this.potentialRisks = const [],
    this.skinTypes = const [],
    this.compatibility,
    this.whyItMatters,
    this.source,
  });

  bool get hasDocumentedBenefits =>
      documentedBenefits != null && documentedBenefits!.isNotEmpty;

  bool get hasOfficialRecord =>
      inciName != null ||
      cosingRefNo != null ||
      sourceOrganization != null ||
      evidenceReference != null;

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    final docBenefitsRaw = json['documentedBenefits'];
    final List<String>? docBenefits = docBenefitsRaw is List
        ? docBenefitsRaw.map((e) => e.toString()).toList()
        : null;

    return Ingredient(
      name: json['name'] as String? ?? json['inciName'] as String? ?? '',
      normalizedName: (json['normalizedName'] as String? ??
              json['inciName'] as String? ??
              '')
          .toLowerCase()
          .trim(),
      inciName: json['inciName'] as String?,
      cosingRefNo: json['cosingRefNo'] as String?,
      casNumber: json['casNumber'] as String?,
      ingredientFunction: (json['ingredientFunction'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      ingredientDescription: json['ingredientDescription'] as String?,
      documentedBenefits: docBenefits,
      skinCompatibility: json['skinCompatibility'] as String?,
      safetyInformation: json['safetyInformation'] as String?,
      usageRestrictions: json['usageRestrictions'] as String?,
      sourceOrganization: json['sourceOrganization'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      evidenceReference: json['evidenceReference'] as String?,
      category: json['category'] as String?,
      potentialRisks: (json['potentialRisks'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      skinTypes: (json['skinTypes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      compatibility:
          json['compatibility'] as String? ?? json['skinCompatibility'] as String?,
      whyItMatters: json['whyItMatters'] as String?,
      source: json['source'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'normalizedName': normalizedName,
      'inciName': inciName,
      'cosingRefNo': cosingRefNo,
      'casNumber': casNumber,
      'ingredientFunction': ingredientFunction,
      'ingredientDescription': ingredientDescription,
      'documentedBenefits': documentedBenefits,
      'skinCompatibility': skinCompatibility,
      'safetyInformation': safetyInformation,
      'usageRestrictions': usageRestrictions,
      'sourceOrganization': sourceOrganization,
      'sourceUrl': sourceUrl,
      'evidenceReference': evidenceReference,
      'category': category,
      'potentialRisks': potentialRisks,
      'skinTypes': skinTypes,
      'compatibility': compatibility,
      'whyItMatters': whyItMatters,
      'source': source,
    };
  }

  Ingredient copyWith({
    String? name,
    String? normalizedName,
    String? inciName,
    String? cosingRefNo,
    String? casNumber,
    List<String>? ingredientFunction,
    String? ingredientDescription,
    List<String>? documentedBenefits,
    String? skinCompatibility,
    String? safetyInformation,
    String? usageRestrictions,
    String? sourceOrganization,
    String? sourceUrl,
    String? evidenceReference,
    String? category,
    List<String>? potentialRisks,
    List<String>? skinTypes,
    String? compatibility,
    String? whyItMatters,
    String? source,
  }) {
    return Ingredient(
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      inciName: inciName ?? this.inciName,
      cosingRefNo: cosingRefNo ?? this.cosingRefNo,
      casNumber: casNumber ?? this.casNumber,
      ingredientFunction: ingredientFunction ?? this.ingredientFunction,
      ingredientDescription:
          ingredientDescription ?? this.ingredientDescription,
      documentedBenefits: documentedBenefits ?? this.documentedBenefits,
      skinCompatibility: skinCompatibility ?? this.skinCompatibility,
      safetyInformation: safetyInformation ?? this.safetyInformation,
      usageRestrictions: usageRestrictions ?? this.usageRestrictions,
      sourceOrganization: sourceOrganization ?? this.sourceOrganization,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      evidenceReference: evidenceReference ?? this.evidenceReference,
      category: category ?? this.category,
      potentialRisks: potentialRisks ?? this.potentialRisks,
      skinTypes: skinTypes ?? this.skinTypes,
      compatibility: compatibility ?? this.compatibility,
      whyItMatters: whyItMatters ?? this.whyItMatters,
      source: source ?? this.source,
    );
  }
}
