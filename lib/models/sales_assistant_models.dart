List<String> _toStringList(dynamic value) {
  if (value is! List) return [];
  return value.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
}

class SalesAssistantData {
  final List<CustomerType> customerTypes;
  final List<SalesScript> scripts;
  final DrgGuide drgGuide;
  final List<Objection> objections;
  final ServiceComparison serviceComparison;
  final List<TopAgentCase> topAgentCases;
  final List<TransitionScript> transitionScripts;

  SalesAssistantData({
    required this.customerTypes,
    required this.scripts,
    required this.drgGuide,
    required this.objections,
    required this.serviceComparison,
    required this.topAgentCases,
    required this.transitionScripts,
  });

  factory SalesAssistantData.fromJson(Map<String, dynamic> json) {
    return SalesAssistantData(
      customerTypes: (json['customerTypes'] as List?)
          ?.map((e) => CustomerType.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
      scripts: (json['scripts'] as List?)
          ?.map((e) => SalesScript.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
      drgGuide: DrgGuide.fromJson(json['drgGuide'] is Map<String, dynamic> ? json['drgGuide'] : {}),
      objections: (json['objections'] as List?)
          ?.map((e) => Objection.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
      serviceComparison: ServiceComparison.fromJson(json['serviceComparison'] is Map<String, dynamic> ? json['serviceComparison'] : {}),
      topAgentCases: (json['topAgentCases'] as List?)
          ?.map((e) => TopAgentCase.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
      transitionScripts: (json['transitionScripts'] as List?)
          ?.map((e) => TransitionScript.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
    );
  }
}

class CustomerType {
  final String type;
  final String icon;
  final String color;
  final String description;
  final String recommendedProducts;
  final String customerProfile;
  final List<String> keyNeeds;
  final String salesScript;
  final List<DefenseTip> defenseTips;
  final CustomerCase? caseStudy;
  final String? caseStudyDetail;

  CustomerType({
    required this.type,
    required this.icon,
    required this.color,
    required this.description,
    required this.recommendedProducts,
    required this.customerProfile,
    required this.keyNeeds,
    required this.salesScript,
    required this.defenseTips,
    this.caseStudy,
    this.caseStudyDetail,
  });

  factory CustomerType.fromJson(Map<String, dynamic> json) {
    return CustomerType(
      type: (json['type'] as String?) ?? '',
      icon: (json['icon'] as String?) ?? '',
      color: (json['color'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      recommendedProducts: (json['recommendedProducts'] as String?) ?? '',
      customerProfile: (json['customerProfile'] as String?) ?? '',
      keyNeeds: _toStringList(json['keyNeeds']),
      salesScript: (json['salesScript'] as String?) ?? '',
      defenseTips: (json['defenseTips'] as List?)
          ?.map((e) => DefenseTip.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
      caseStudy: json['caseStudy'] is Map<String, dynamic>
          ? CustomerCase.fromJson(json['caseStudy'])
          : null,
      caseStudyDetail: (json['caseStudyDetail'] as String?) ?? '',
    );
  }
}

class DefenseTip {
  final String question;
  final String answer;

  DefenseTip({required this.question, required this.answer});

  factory DefenseTip.fromJson(Map<String, dynamic> json) {
    return DefenseTip(
      question: (json['question'] as String?) ?? '',
      answer: (json['answer'] as String?) ?? '',
    );
  }
}

class CustomerCase {
  final String name;
  final String? age;
  final String? profile;
  final String approach;

  CustomerCase({
    required this.name,
    this.age,
    this.profile,
    required this.approach,
  });

  factory CustomerCase.fromJson(Map<String, dynamic> json) {
    return CustomerCase(
      name: (json['name'] as String?) ?? '',
      age: json['age']?.toString(),
      profile: (json['profile'] as String?) ?? '',
      approach: (json['approach'] as String?) ?? '',
    );
  }
}

class SalesScript {
  final String scenario;
  final String category;
  final String summary;
  final String content;

  SalesScript({
    required this.scenario,
    required this.category,
    required this.summary,
    required this.content,
  });

  factory SalesScript.fromJson(Map<String, dynamic> json) {
    return SalesScript(
      scenario: (json['scenario'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
    );
  }
}

class DrgGuide {
  final String summary;
  final String whatIsDRG;
  final List<String> backgroundData;
  final List<String> impactOnPatients;
  final List<String> howInsuranceHelps;

  DrgGuide({
    required this.summary,
    required this.whatIsDRG,
    required this.backgroundData,
    required this.impactOnPatients,
    required this.howInsuranceHelps,
  });

  factory DrgGuide.fromJson(Map<String, dynamic> json) {
    return DrgGuide(
      summary: (json['summary'] as String?) ?? '',
      whatIsDRG: (json['whatIsDRG'] as String?) ?? '',
      backgroundData: _toStringList(json['backgroundData']),
      impactOnPatients: _toStringList(json['impactOnPatients']),
      howInsuranceHelps: _toStringList(json['howInsuranceHelps']),
    );
  }
}

class Objection {
  final String question;
  final String category;
  final String keyPoint;
  final List<String> responses;

  Objection({
    required this.question,
    required this.category,
    required this.keyPoint,
    required this.responses,
  });

  factory Objection.fromJson(Map<String, dynamic> json) {
    return Objection(
      question: (json['question'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      keyPoint: (json['keyPoint'] as String?) ?? '',
      responses: _toStringList(json['responses']),
    );
  }
}

class ServiceComparison {
  final String description;
  final List<String> versionOrder;
  final Map<String, String> versionDescriptions;
  final List<ServiceItem> serviceItems;

  ServiceComparison({
    required this.description,
    required this.versionOrder,
    required this.versionDescriptions,
    required this.serviceItems,
  });

  factory ServiceComparison.fromJson(Map<String, dynamic> json) {
    return ServiceComparison(
      description: (json['description'] as String?) ?? '',
      versionOrder: _toStringList(json['versionOrder']),
      versionDescriptions:
          (json['versionDescriptions'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(k, v?.toString() ?? ''),
      ) ?? {},
      serviceItems: (json['serviceItems'] as List?)
          ?.map((e) => ServiceItem.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
    );
  }
}

class ServiceItem {
  final String name;
  final Map<String, String> values;

  ServiceItem({required this.name, required this.values});

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] as String?) ?? '';
    final values = <String, String>{};
    for (final entry in json.entries) {
      if (entry.key != 'name') {
        values[entry.key] = entry.value?.toString() ?? '';
      }
    }
    return ServiceItem(name: name, values: values);
  }
}

class TopAgentCase {
  final String name;
  final String achievement;
  final String approach;
  final String detail;

  TopAgentCase({
    required this.name,
    required this.achievement,
    required this.approach,
    required this.detail,
  });

  factory TopAgentCase.fromJson(Map<String, dynamic> json) {
    return TopAgentCase(
      name: (json['name'] as String?) ?? '',
      achievement: (json['achievement'] as String?) ?? '',
      approach: (json['approach'] as String?) ?? '',
      detail: (json['detail'] as String?) ?? '',
    );
  }
}

class ServiceManual {
  final Map<String, VersionServiceManual> versions;
  ServiceManual({required this.versions});
  factory ServiceManual.fromJson(Map<String, dynamic> json) {
    final versions = json['versions'];
    return ServiceManual(
      versions: versions is Map<String, dynamic>
          ? versions.map((k, v) => MapEntry(k, VersionServiceManual.fromJson(v is Map<String, dynamic> ? v : {})))
          : {},
    );
  }
}

class VersionServiceManual {
  final String description;
  final List<ServiceScene> serviceScene;
  VersionServiceManual({required this.description, required this.serviceScene});
  factory VersionServiceManual.fromJson(Map<String, dynamic> json) {
    return VersionServiceManual(
      description: (json['description'] as String?) ?? '',
      serviceScene: (json['serviceScene'] as List?)
          ?.map((e) => ServiceScene.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
    );
  }
}

class ServiceScene {
  final String scene;
  final List<ManualService> services;
  ServiceScene({required this.scene, required this.services});
  factory ServiceScene.fromJson(Map<String, dynamic> json) {
    return ServiceScene(
      scene: (json['scene'] as String?) ?? '',
      services: (json['services'] as List?)
          ?.map((e) => ManualService.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList() ?? [],
    );
  }
}

class ManualService {
  final String name;
  final String limit;
  final String content;
  final String standard;
  final String condition;
  ManualService({
    required this.name,
    required this.limit,
    required this.content,
    required this.standard,
    required this.condition,
  });
  factory ManualService.fromJson(Map<String, dynamic> json) {
    return ManualService(
      name: (json['name'] as String?) ?? '',
      limit: (json['limit'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      standard: (json['standard'] as String?) ?? '',
      condition: (json['condition'] as String?) ?? '',
    );
  }
}

class TransitionScript {
  final String scenario;
  final String scenarioType;
  final String summary;
  final String content;
  final List<String> keyPoints;
  final String recommendedProducts;
  final String useCase;

  TransitionScript({
    required this.scenario,
    required this.scenarioType,
    required this.summary,
    required this.content,
    required this.keyPoints,
    required this.recommendedProducts,
    required this.useCase,
  });

  factory TransitionScript.fromJson(Map<String, dynamic> json) {
    return TransitionScript(
      scenario: (json['scenario'] as String?) ?? '',
      scenarioType: (json['scenarioType'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      keyPoints: _toStringList(json['keyPoints']),
      recommendedProducts: (json['recommendedProducts'] as String?) ?? '',
      useCase: (json['useCase'] as String?) ?? '',
    );
  }
}
