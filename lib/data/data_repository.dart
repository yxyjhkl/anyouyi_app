import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:collection/collection.dart';
import '../models/version.dart';
import '../models/benefit.dart';
import '../models/service_info.dart';
import '../models/note_category.dart';
import '../models/upgrade_path.dart';
import '../models/key_difference.dart';
import '../models/knowledge_entry.dart';
import '../models/version_directory.dart';

/// 数据加载结果，用于启动流程判断是全部成功还是部分失败。
class LoadResult {
  final bool success;
  final List<String> errors;

  const LoadResult({required this.success, required this.errors});

  static const ok = LoadResult(success: true, errors: []);
}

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

  List<InsuranceVersion> get versions => List.unmodifiable(_versions);
  List<Benefit> get benefits => List.unmodifiable(_benefits);
  List<KeyDifference> get keyDifferences => List.unmodifiable(_keyDifferences);
  List<UpgradePath> get upgradePaths => List.unmodifiable(_upgradePaths);
  List<NoteCategory> get notes => List.unmodifiable(_notes);
  List<KnowledgeEntry> get knowledgeEntries => List.unmodifiable(_knowledgeEntries);
  List<VersionDirectory> get versionDirectories => List.unmodifiable(_versionDirectories);
  Map<String, dynamic> get rates => Map.unmodifiable(_rates);
  Map<String, dynamic>? get salesAssistantRaw => _salesAssistantRaw;
  Map<String, dynamic>? get serviceManualRaw => _serviceManualRaw;
  Map<String, dynamic>? get competitorRaw => _competitorRaw;

  /// 并行加载所有 asset，单个文件失败不会导致启动崩溃。
  /// 返回 [LoadResult]，调用方可据此提示“部分数据加载失败”。
  Future<LoadResult> load() async {
    final errors = <String>[];

    Future<List<T>> _safeLoad<T>(
      String path,
      T Function(Map<String, dynamic>) fromJson,
    ) async {
      try {
        return await _loadJson(path, fromJson);
      } catch (e, stack) {
        errors.add('$path: $e');
        debugPrint('[DataRepository] 加载失败 $path\n$e\n$stack');
        return [];
      }
    }

    Future<Map<String, dynamic>?> _safeLoadMap(String path) async {
      try {
        return await _loadRawMap(path);
      } catch (e, stack) {
        errors.add('$path: $e');
        debugPrint('[DataRepository] 加载失败 $path\n$e\n$stack');
        return null;
      }
    }

    await Future.wait([
      _safeLoad('assets/data/versions.json', InsuranceVersion.fromJson)
        .then((v) => _versions = v),
      _safeLoad('assets/data/benefits.json', Benefit.fromJson)
        .then((v) => _benefits = v),
      _safeLoad('assets/data/service_info.json', ServiceInfo.fromJson)
        .then((v) => _serviceInfos = v),
      _safeLoad('assets/data/key_differences.json', KeyDifference.fromJson)
        .then((v) => _keyDifferences = v),
      _safeLoad('assets/data/upgrade_paths.json', UpgradePath.fromJson)
        .then((v) => _upgradePaths = v),
      _safeLoad('assets/data/notes.json', NoteCategory.fromJson)
        .then((v) => _notes = v),
      _safeLoad('assets/data/knowledge_base.json', KnowledgeEntry.fromJson)
        .then((v) => _knowledgeEntries = v),
      _safeLoad('assets/data/version_directories.json', VersionDirectory.fromJson)
        .then((v) => _versionDirectories = v),
      _safeLoadMap('assets/data/rates/rates.json')
        .then((v) => _rates = v ?? {}),
      _safeLoadMap('assets/data/sales_assistant.json')
        .then((v) => _salesAssistantRaw = v),
      _safeLoadMap('assets/data/service_manual.json')
        .then((v) => _serviceManualRaw = v),
      _safeLoadMap('assets/data/competitor_comparison.json')
        .then((v) => _competitorRaw = v),
    ]);

    notifyListeners();
    return errors.isEmpty
        ? LoadResult.ok
        : LoadResult(success: false, errors: errors);
  }

  Future<List<T>> _loadJson<T>(String path, T Function(Map<String, dynamic>) fromJson) async {
    final jsonString = await rootBundle.loadString(path);
    final list = json.decode(jsonString) as List?;
    return list?.map((e) => fromJson(e is Map<String, dynamic> ? e : {})).toList() ?? [];
  }

  Future<Map<String, dynamic>?> _loadRawMap(String path) async {
    final str = await rootBundle.loadString(path);
    final decoded = json.decode(str);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  VersionDirectory? getDirectoryByVersionId(int id) {
    return _versionDirectories.firstWhereOrNull((d) => d.versionId == id);
  }

  InsuranceVersion? getVersionById(int id) {
    return _versions.firstWhereOrNull((v) => v.id == id);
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
    return _serviceInfos.firstWhereOrNull((s) => s.serviceName == serviceName)?.provider;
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

  @override
  void dispose() {
    // 当前为应用级单例，但保留 dispose 以符合 ChangeNotifier 规范。
    super.dispose();
  }
}
