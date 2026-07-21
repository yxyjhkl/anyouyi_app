class VersionBenefitEntry {
  final int versionId;
  final String frequency;
  final String note;

  VersionBenefitEntry({
    required this.versionId,
    required this.frequency,
    this.note = '',
  });

  factory VersionBenefitEntry.fromJson(Map<String, dynamic> json) {
    return VersionBenefitEntry(
      versionId: (json['versionId'] as num?)?.toInt() ?? 0,
      frequency: (json['frequency'] as String?) ?? '—',
      note: (json['note'] as String?) ?? '',
    );
  }
}

class Benefit {
  final String serviceName;
  final String scenario;
  final String description;
  final List<VersionBenefitEntry> versionBenefits;

  Benefit({
    required this.serviceName,
    required this.scenario,
    required this.description,
    required this.versionBenefits,
  });

  factory Benefit.fromJson(Map<String, dynamic> json) {
    return Benefit(
      serviceName: (json['serviceName'] as String?) ?? '',
      scenario: (json['scenario'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      versionBenefits: (json['versionBenefits'] as List?)
          ?.map((e) => VersionBenefitEntry.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
    );
  }
}
