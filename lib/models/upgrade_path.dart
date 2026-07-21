class UpgradeStep {
  final int order;
  final int? versionId;
  final int? baseVersionId;
  final int? addonVersionId;
  final String action;
  final String? newServices;
  final String? description;
  final String audience;

  UpgradeStep({
    required this.order,
    this.versionId,
    this.baseVersionId,
    this.addonVersionId,
    required this.action,
    this.newServices,
    this.description,
    required this.audience,
  });

  factory UpgradeStep.fromJson(Map<String, dynamic> json) {
    return UpgradeStep(
      order: (json['order'] as num?)?.toInt() ?? 0,
      versionId: (json['versionId'] as num?)?.toInt(),
      baseVersionId: (json['baseVersionId'] as num?)?.toInt(),
      addonVersionId: (json['addonVersionId'] as num?)?.toInt(),
      action: (json['action'] as String?) ?? '',
      newServices: (json['newServices'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      audience: (json['audience'] as String?) ?? '',
    );
  }
}

class UpgradePath {
  final String pathName;
  final String description;
  final List<UpgradeStep> steps;

  UpgradePath({required this.pathName, required this.description, required this.steps});

  factory UpgradePath.fromJson(Map<String, dynamic> json) {
    return UpgradePath(
      pathName: (json['pathName'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      steps: (json['steps'] as List?)
          ?.map((e) => UpgradeStep.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
    );
  }
}
