import '../models/version.dart';
import '../models/benefit.dart';
import '../data/data_repository.dart';

class QueryResult {
  final String summary;
  final List<InsuranceVersion>? versions;
  final Benefit? benefit;
  final String? frequency;

  QueryResult({
    required this.summary,
    this.versions,
    this.benefit,
    this.frequency,
  });
}

class QueryEngine {
  final DataRepository _repo;

  QueryEngine(this._repo);

  QueryResult? query(String input) {
    final text = input.trim();
    if (text.isEmpty) return null;

    for (final v in _repo.versions) {
      if (text.contains(v.name) && (text.contains('什么服务') || text.contains('什么权益') || text.contains('有哪些'))) {
        final benefits = _repo.getBenefitsByVersionId(v.id);
        final serviceNames = benefits.map((b) => b.serviceName).join('、');
        return QueryResult(
          summary: '${v.name}包含 $serviceNames 等${benefits.length}项服务',
          versions: [v],
        );
      }
    }

    for (final b in _repo.benefits) {
      if (text.contains(b.serviceName) && (text.contains('哪个版本') || text.contains('有吗') || text.contains('哪些') || text.contains('有没有'))) {
        final available = <InsuranceVersion>[];
        for (final vb in b.versionBenefits) {
          if (vb.frequency != '—') {
            final v = _repo.getVersionById(vb.versionId);
            if (v != null) available.add(v);
          }
        }
        final names = available.map((v) => v.name).join('、');
        return QueryResult(
          summary: '提供${b.serviceName}的版本有：$names',
          versions: available,
          benefit: b,
        );
      }
    }

    for (final v in _repo.versions) {
      if (text.contains(v.name)) {
        for (final b in _repo.benefits) {
          if (text.contains(b.serviceName)) {
            final freq = _repo.getFrequency(v.id, b.serviceName);
            final has = freq != '—';
            return QueryResult(
              summary: has ? '${v.name}提供${b.serviceName}，频率：$freq' : '${v.name}不提供${b.serviceName}',
              benefit: b,
              frequency: freq,
            );
          }
        }
      }
    }

    for (final b in _repo.benefits) {
      if (text.contains(b.serviceName) && (text.contains('几次') || text.contains('多少次'))) {
        final parts = <String>[];
        for (final vb in b.versionBenefits) {
          if (vb.frequency != '—') {
            final v = _repo.getVersionById(vb.versionId);
            if (v != null) parts.add('${v.name}：${vb.frequency}');
          }
        }
        return QueryResult(
          summary: '${b.serviceName}服务次数：\n${parts.join('\n')}',
          benefit: b,
        );
      }
    }

    if (text.contains('最高端') || text.contains('最全面') || text.contains('最好') || text.contains('旗舰')) {
      final top = _repo.versions.where((v) => v.benefitCount >= 16).toList();
      return QueryResult(
        summary: '最高端版本推荐：${top.map((v) => v.name).join('、')}',
        versions: top,
      );
    }

    if (text.contains('最便宜') || text.contains('最基础') || text.contains('入门')) {
      final basic = _repo.versions.where((v) => v.benefitCount <= 8).toList();
      return QueryResult(
        summary: '入门基础版本：${basic.map((v) => v.name).join('、')}',
        versions: basic,
      );
    }

    if (text.contains('慢病') || text.contains('核保') || text.contains('易核') || text.contains('健康异常')) {
      final yihe = _repo.versions.where((v) => v.name.contains('易核')).toList();
      return QueryResult(
        summary: '核保宽松版本推荐：${yihe.map((v) => v.name).join('、')}\n适合健康异常/慢病人群',
        versions: yihe,
      );
    }

    for (final b in _repo.benefits) {
      if (b.serviceName.contains(text) || text.contains(b.serviceName)) {
        final available = <InsuranceVersion>[];
        for (final vb in b.versionBenefits) {
          if (vb.frequency != '—') {
            final v = _repo.getVersionById(vb.versionId);
            if (v != null) available.add(v);
          }
        }
        if (available.isNotEmpty) {
          return QueryResult(
            summary: '提供${b.serviceName}的版本：${available.map((v) => v.name).join('、')}',
            versions: available,
            benefit: b,
          );
        }
      }
    }

    return QueryResult(summary: '抱歉，未能理解您的查询。试试输入如"惠享版有什么服务"或"哪个版本有陪诊"');
  }
}
