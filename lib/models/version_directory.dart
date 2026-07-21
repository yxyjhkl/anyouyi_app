class VersionDirectory {
  final int versionId;
  final String name;
  final String generalDrugList;
  final bool internetHospitalDrugs;
  final bool cancerDrugList;
  final bool cartDrugList;
  final bool clinicalImportDrugs;
  final bool deviceList;
  final String deviceLimit;
  final bool geneTestCoverage;
  final String hospitalType;
  final bool excludeExpensive;
  final bool directBilling;
  final String guaranteedRenewal;
  final String waitingPeriod;
  final String trialPeriod;
  final String firstInsuredAge;
  final String residenceRequirement;
  final String coverageRegion;
  final String notes;

  VersionDirectory({
    required this.versionId,
    required this.name,
    required this.generalDrugList,
    required this.internetHospitalDrugs,
    required this.cancerDrugList,
    required this.cartDrugList,
    required this.clinicalImportDrugs,
    required this.deviceList,
    this.deviceLimit = '',
    required this.geneTestCoverage,
    required this.hospitalType,
    required this.excludeExpensive,
    required this.directBilling,
    required this.guaranteedRenewal,
    this.waitingPeriod = '',
    this.trialPeriod = '',
    this.firstInsuredAge = '',
    this.residenceRequirement = '',
    this.coverageRegion = '',
    required this.notes,
  });

  factory VersionDirectory.fromJson(Map<String, dynamic> json) {
    return VersionDirectory(
      versionId: (json['versionId'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      generalDrugList: (json['generalDrugList'] as String?) ?? '',
      internetHospitalDrugs: json['internetHospitalDrugs'] == true,
      cancerDrugList: json['cancerDrugList'] == true,
      cartDrugList: json['cartDrugList'] == true,
      clinicalImportDrugs: json['clinicalImportDrugs'] == true,
      deviceList: json['deviceList'] == true,
      deviceLimit: (json['deviceLimit'] as String?) ?? '',
      geneTestCoverage: json['geneTestCoverage'] == true,
      hospitalType: (json['hospitalType'] as String?) ?? '',
      excludeExpensive: json['excludeExpensive'] == true,
      directBilling: json['directBilling'] == true,
      guaranteedRenewal: (json['guaranteedRenewal'] as String?) ?? '',
      waitingPeriod: (json['waitingPeriod'] as String?) ?? '',
      trialPeriod: (json['trialPeriod'] as String?) ?? '',
      firstInsuredAge: (json['firstInsuredAge'] as String?) ?? '',
      residenceRequirement: (json['residenceRequirement'] as String?) ?? '',
      coverageRegion: (json['coverageRegion'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? '',
    );
  }

  String get drugsSummary {
    final parts = <String>[];
    if (internetHospitalDrugs) parts.add('互联网医院药品');
    if (cancerDrugList) parts.add('恶性肿瘤特药');
    if (cartDrugList) parts.add('CAR-T药品');
    if (clinicalImportDrugs) parts.add('临床急需进口药');
    if (deviceList) parts.add('重大疾病器械');
    if (geneTestCoverage) parts.add('基因检测');
    return parts.isNotEmpty ? parts.join('、') : '一般药械目录';
  }

  bool get hasAdvancedDrugs => internetHospitalDrugs || cancerDrugList || cartDrugList || clinicalImportDrugs;
}
