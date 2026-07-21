class InsuranceVersion {
  final int id;
  final String name;
  final String insuranceProduct;
  final String versionDate;
  final String scenarios;
  final int benefitCount;
  final String featuredService;
  final String targetAudience;
  final int upgradeOrder;

  InsuranceVersion({
    required this.id,
    required this.name,
    required this.insuranceProduct,
    required this.versionDate,
    required this.scenarios,
    required this.benefitCount,
    required this.featuredService,
    required this.targetAudience,
    required this.upgradeOrder,
  });

  factory InsuranceVersion.fromJson(Map<String, dynamic> json) {
    return InsuranceVersion(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      insuranceProduct: (json['insuranceProduct'] as String?) ?? '',
      versionDate: (json['versionDate'] as String?) ?? '',
      scenarios: (json['scenarios'] as String?) ?? '',
      benefitCount: (json['benefitCount'] as num?)?.toInt() ?? 0,
      featuredService: (json['featuredService'] as String?) ?? '',
      targetAudience: (json['targetAudience'] as String?) ?? '',
      upgradeOrder: (json['upgradeOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
