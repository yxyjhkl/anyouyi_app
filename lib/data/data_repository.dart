import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/version.dart';
import '../models/benefit.dart';
import '../models/service_info.dart';
import '../models/note_category.dart';
import '../models/upgrade_path.dart';
import '../models/key_difference.dart';
import '../models/knowledge_entry.dart';
import '../models/version_directory.dart';

class DataRepository extends ChangeNotifier {
  List<InsuranceVersion> _versions = [];
  List<Benefit> _benefits = [];
  List<ServiceInfo> _serviceInfos = [];
  List<KeyDifference> _keyDifferences = [];
  List<UpgradePath> _upgradePaths = [];
  List<NoteCategory> _notes = [];
  List<KnowledgeEntry> _knowledgeEntries = [];
  List<VersionDirectory> _versionDirectories = [];
  Map<String, dynamic> _rates = {};
  Map<String, dynamic>? _salesAssistantRaw;
  Map<String, dynamic>? _serviceManualRaw;
  Map<String, dynamic>? _competitorRaw;

  List<InsuranceVersion> get versions => _versions;
  List<Benefit> get benefits => _benefits;
  List<KeyDifference> get keyDifferences => _keyDifferences;
  List<UpgradePath> get upgradePaths => _upgradePaths;
  List<NoteCategory> get notes => _notes;
  List<KnowledgeEntry> get knowledgeEntries => _knowledgeEntries;
  List<VersionDirectory> get versionDirectories => _versionDirectories;
  Map<String, dynamic> get rates => _rates;
  Map<String, dynamic>? get salesAssistantRaw => _salesAssistantRaw;
  Map<String, dynamic>? get serviceManualRaw => _serviceManualRaw;
  Map<String, dynamic>? get competitorRaw => _competitorRaw;

  Future<void> load() async {
    _versions = await _loadJson('assets/data/versions.json', (e) => InsuranceVersion.fromJson(e));
    _benefits = await _loadJson('assets/data/benefits.json', (e) => Benefit.fromJson(e));
    _serviceInfos = await _loadJson('assets/data/service_info.json', (e) => ServiceInfo.fromJson(e));
    _keyDifferences = await _loadJson('assets/data/key_differences.json', (e) => KeyDifference.fromJson(e));
    _upgradePaths = await _loadJson('assets/data/upgrade_paths.json', (e) => UpgradePath.fromJson(e));
    _notes = await _loadJson('assets/data/notes.json', (e) => NoteCategory.fromJson(e));
    _knowledgeEntries = await _loadJson('assets/data/knowledge_base.json', (e) => KnowledgeEntry.fromJson(e));
    _versionDirectories = await _loadJson('assets/data/version_directories.json', (e) => VersionDirectory.fromJson(e));
    final ratesStr = await rootBundle.loadString('assets/data/rates/rates.json');
    _rates = json.decode(ratesStr) as Map<String, dynamic>;
    _salesAssistantRaw = await _loadRawMap('assets/data/sales_assistant.json');
    _serviceManualRaw = await _loadRawMap('assets/data/service_manual.json');
    _competitorRaw = await _loadRawMap('assets/data/competitor_comparison.json');
    notifyListeners();
  }

  Future<List<T>> _loadJson<T>(String path, T Function(Map<String, dynamic>) fromJson) async {
    final jsonString = await rootBundle.loadString(path);
    final list = json.decode(jsonString) as List;
    return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>?> _loadRawMap(String path) async {
    try {
      final str = await rootBundle.loadString(path);
      return json.decode(str) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  VersionDirectory? getDirectoryByVersionId(int id) {
    try {
      return _versionDirectories.firstWhere((d) => d.versionId == id);
    } catch (_) {
      return null;
    }
  }

  InsuranceVersion? getVersionById(int id) {
    try {
      return _versions.firstWhere((v) => v.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Benefit> getBenefitsByVersionId(int versionId) {
    return _benefits.where((b) {
      return b.versionBenefits.any((vb) => vb.versionId == versionId && vb.frequency != '—');
    }).toList();
  }

  String getFrequency(int versionId, String serviceName) {
    for (final benefit in _benefits) {
      if (benefit.serviceName == serviceName) {
        for (final vb in benefit.versionBenefits) {
          if (vb.versionId == versionId) return vb.frequency;
        }
      }
    }
    return '—';
  }

  String? getProvider(String serviceName) {
    try {
      return _serviceInfos.firstWhere((s) => s.serviceName == serviceName).provider;
    } catch (_) {
      return null;
    }
  }

  List<InsuranceVersion> searchService(String keyword) {
    final matchedIds = <int>{};
    for (final benefit in _benefits) {
      if (benefit.serviceName.contains(keyword)) {
        for (final vb in benefit.versionBenefits) {
          if (vb.frequency != '—') matchedIds.add(vb.versionId);
        }
      }
    }
    return _versions.where((v) => matchedIds.contains(v.id)).toList();
  }

  List<String> getAllScenarios() {
    final set = <String>{};
    for (final b in _benefits) {
      if (b.scenario.isNotEmpty) set.add(b.scenario);
    }
    return set.toList()..sort();
  }
}
