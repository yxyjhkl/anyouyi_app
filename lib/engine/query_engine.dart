import '../models/version.dart';
import '../models/benefit.dart';
import '../data/data_repository.dart';
import 'knowledge_engine.dart';

class QueryResult {
  final String summary;
  final List<InsuranceVersion>? versions;
  final Benefit? benefit;
  final String? frequency;

  const QueryResult({
    required this.summary,
    this.versions,
    this.benefit,
    this.frequency,
  });
}

typedef _Rule = QueryResult? Function(String text);

class QueryEngine {
  final DataRepository _repo;

  QueryEngine(this._repo);

  QueryResult? query(String input) {
    final text = input.trim();
    if (text.isEmpty) return null;

    final normalized = KnowledgeEngine.normalize(text);

    for (final rule in _rules) {
      final result = rule(normalized);
      if (result != null) return result;
    }

    return const QueryResult(
      summary: '抱歉，未能理解您的查询。试试输入如"惠享版有什么服务"或"哪个版本有陪诊"',
    );
  }

  List<_Rule> get _rules => [
    _queryVersionServices,
    _queryServiceVersions,
    _queryVersionServiceFrequency,
    _queryServiceFrequency,
    _queryTopVersions,
    _queryBasicVersions,
    _queryYiheVersions,
    _fallbackServiceMatch,
  ];

  /// "XX版有什么服务/权益"
  QueryResult? _queryVersionServices(String text) {
    final keywords = ['什么服务', '什么权益', '有哪些'];
    if (!keywords.any((k) => text.contains(k))) return null;

    for (final v in _repo.versions) {
      if (text.contains(v.name)) {
        final benefits = _repo.getBenefitsByVersionId(v.id);
        final serviceNames = benefits.map((b) => b.serviceName).join('、');
        return QueryResult(
          summary: '${v.name}包含 $serviceNames 等${benefits.length}项服务',
          versions: [v],
        );
      }
    }
    return null;
  }

  /// "XX服务哪个版本有/哪些版本有"
  QueryResult? _queryServiceVersions(String text) {
    final keywords = ['哪个版本', '有吗', '哪些', '有没有'];
    if (!keywords.any((k) => text.contains(k))) return null;

    for (final b in _repo.benefits) {
      if (text.contains(b.serviceName)) {
        final available = _availableVersions(b);
        if (available.isEmpty) continue;
        final names = available.map((v) => v.name).join('、');
        return QueryResult(
          summary: '提供${b.serviceName}的版本有：$names',
          versions: available,
          benefit: b,
        );
      }
    }
    return null;
  }

  /// "XX版XX服务有吗/多少次"
  QueryResult? _queryVersionServiceFrequency(String text) {
    for (final v in _repo.versions) {
      if (!text.contains(v.name)) continue;
      for (final b in _repo.benefits) {
        if (!text.contains(b.serviceName)) continue;
        final freq = _repo.getFrequency(v.id, b.serviceName);
        final has = freq != '—';
        return QueryResult(
          summary: has ? '${v.name}提供${b.serviceName}，频率：$freq' : '${v.name}不提供${b.serviceName}',
          benefit: b,
          frequency: freq,
        );
      }
    }
    return null;
  }

  /// "XX服务几次/多少次"
  QueryResult? _queryServiceFrequency(String text) {
    if (!text.contains('几次') && !text.contains('多少次')) return null;

    for (final b in _repo.benefits) {
      if (text.contains(b.serviceName)) {
        final parts = <String>[];
        for (final vb in b.versionBenefits) {
          if (vb.frequency != '—') {
            final v = _repo.getVersionById(vb.versionId);
            if (v != null) parts.add('${v.name}：${vb.frequency}');
          }
        }
        if (parts.isEmpty) continue;
        return QueryResult(
          summary: '${b.serviceName}服务次数：\n${parts.join('\n')}',
          benefit: b,
        );
      }
    }
    return null;
  }

  /// "最高端/最全面/最好/旗舰"
  QueryResult? _queryTopVersions(String text) {
    final keywords = ['最高端', '最全面', '最好', '旗舰'];
    if (!keywords.any((k) => text.contains(k))) return null;

    final top = _repo.versions.where((v) => v.benefitCount >= 16).toList();
    return QueryResult(
      summary: '最高端版本推荐：${top.map((v) => v.name).join('、')}',
      versions: top,
    );
  }

  /// "最便宜/最基础/入门"
  QueryResult? _queryBasicVersions(String text) {
    final keywords = ['最便宜', '最基础', '入门'];
    if (!keywords.any((k) => text.contains(k))) return null;

    final basic = _repo.versions.where((v) => v.benefitCount <= 8).toList();
    return QueryResult(
      summary: '入门基础版本：${basic.map((v) => v.name).join('、')}',
      versions: basic,
    );
  }

  /// "慢病/核保/易核/健康异常"
  QueryResult? _queryYiheVersions(String text) {
    final keywords = ['慢病', '核保', '易核', '健康异常'];
    if (!keywords.any((k) => text.contains(k))) return null;

    final yihe = _repo.versions.where((v) => v.name.contains('易核')).toList();
    return QueryResult(
      summary: '核保宽松版本推荐：${yihe.map((v) => v.name).join('、')}\n适合健康异常/慢病人群',
      versions: yihe,
    );
  }

  /// 兜底：按服务名模糊匹配
  QueryResult? _fallbackServiceMatch(String text) {
    for (final b in _repo.benefits) {
      if (b.serviceName.contains(text) || text.contains(b.serviceName)) {
        final available = _availableVersions(b);
        if (available.isNotEmpty) {
          return QueryResult(
            summary: '提供${b.serviceName}的版本：${available.map((v) => v.name).join('、')}',
            versions: available,
            benefit: b,
          );
        }
      }
    }
    return null;
  }

  List<InsuranceVersion> _availableVersions(Benefit benefit) {
    final result = <InsuranceVersion>[];
    for (final vb in benefit.versionBenefits) {
      if (vb.frequency != '—') {
        final v = _repo.getVersionById(vb.versionId);
        if (v != null) result.add(v);
      }
    }
    return result;
  }
}
