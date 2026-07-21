import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('使用帮助')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionHeader(title: '应用简介'),
          const SummaryCard(text: '安有医权益是一款面向平安人寿业务员的辅助工具，整合了e生保系列医疗险的产品信息、条款要点、销售话术、服务手册等内容，帮助您在展业过程中快速查询和对比产品信息。'),
          const SectionHeader(title: '底部导航说明'),
          _navGuide('问答', Icons.chat, '智能问答引擎。输入关键词即可查询产品责任、运营规则、投保核保、药品目录等知识。支持版本对比和条款原文查询。'),
          _navGuide('对比', Icons.compare_arrows, '多版本横向对比。选择2-3个版本，可查看核心参数（等待期/犹豫期/投保年龄/保障区域）、药品和医院目录、保险责任逐项对比。'),
          _navGuide('首页', Icons.home, '版本总览。展示所有e生保系列版本卡片，点击可查看详情。顶部快捷入口可进入升级路径、费率查询、注意事项。'),
          _navGuide('销售', Icons.assistant, '销售助手。包含六大功能模块：分客群策略、话术速查、DRG解读、异议处理、服务对比、产品彩页。'),
          _navGuide('推荐', Icons.recommend, '产品推荐工具。通过问卷了解客户需求，系统自动推荐适合的版本和费率测算。'),
          const SectionHeader(title: '销售助手使用指南'),
          _featureGuide('分客群策略', '按客户类型（价格敏感型/追求稳定型/追求品质型/高端需求型）展示对应的推荐产品、话术、防守TIPS和真实案例。点击话术区域可展开全文。'),
          _featureGuide('话术速查', '按场景分类的话术库，涵盖社保普及、DRG切入、三忧三心框架、各客群方案讲解、企业获客等场景。直接复制使用。'),
          _featureGuide('DRG解读', 'DRG医保改革政策说明，包含背景数据、对患者的影响、商业医疗险的应对方案，可用于客户观念导入。'),
          _featureGuide('异议处理', '常见客户异议及应对思路。按类别展示，点击可查看完整应对策略。'),
          _featureGuide('服务对比', '安有医健康服务手册内容，按版本Tab切换。每个服务卡片显示名称、次数限额，点击弹出详情查看完整服务内容、服务标准（响应时效/完成时效）、启动条件。'),
          _featureGuide('彩页', 'e生保产品彩页图库。网格浏览，点击进入全屏翻页模式，支持双指缩放查看细节。'),
          const SectionHeader(title: '智能问答使用技巧'),
          _bullet('直接输入产品名称（如"惠享版""尊享版"）查询版本信息'),
          _bullet('输入"等待期""犹豫期""责任免除"等关键词查询条款原文'),
          _bullet('输入"特药""目录""清单""药品"等关键词查询药械目录'),
          _bullet('输入"投保""核保""健康告知"等关键词查询投保规则'),
          _bullet('输入服务名称（如"在线问诊""住院垫付"）查询服务信息'),
          const SectionHeader(title: '版本对比使用技巧'),
          _bullet('第一步：在对比页选择2-3个需要对比的版本'),
          _bullet('第二步：查看顶部核心参数区（等待期、犹豫期等）'),
          _bullet('第三步：滑动查看药品和医院目录对比'),
          _bullet('第四步：滑动查看保险责任逐项对比'),
          _bullet('提示：慧享版等待期90天、犹豫期20天，与其他版本不同，请特别注意'),
          const SectionHeader(title: '数据来源'),
          const SummaryCard(text: '本应用数据来源于平安人寿官方公开资料，包括：\n\n'
              '• 产品条款PDF（悦享2650/惠享594/尊享596/加享595/颐享597/易核26/尊享易核）\n'
              '• 安有医健康服务手册（惠享/悦享/尊享/颐享/加享3计划/尊享易核/易核26）\n'
              '• 产品资料库培训材料（销售逻辑/产品解读/DRG政策等）\n'
              '• Q&A问答规则列表\n'
              '• 药品和医院目录\n\n'
              '数据更新日期：2025年-2026年'),
          const SectionHeader(title: '版本记录'),
          const SummaryCard(text: 'v1.0 — 初始版本\n'
              '• 产品列表与详情\n'
              '• 多版本对比\n'
              '• 智能问答\n'
              '• 产品推荐\n'
              '• 费率查询\n\n'
              'v2.0 — 深度整合\n'
              '• 销售助手（客群策略/话术/DRG/异议/服务对比）\n'
              '• 产品条款知识库（等待期/犹豫期/保障区域等）\n'
              '• 药品和医院目录\n'
              '• 产品彩页图库\n'
              '• 服务手册详情\n'
              '• 易核26/尊享易核版支持\n\n'
              'v2.1 — 功能增强\n'
              '• 全局导航抽屉（侧滑/菜单按钮快速跳转）\n'
              '• 对比页一键截图分享\n'
              '• 销售助手新增"转介话术"Tab\n'
              '• 同业百万医疗对比（9家竞品全维度对比）\n'
              '• 产品建议书（选产品+年龄，生成精美建议书并保存/分享）\n'
              '• 全局搜索（跨知识库/话术/服务/版本搜索）\n'
              '• 条款PDF原文在线阅读\n'
              '• 收藏功能（版本收藏，首页快捷查看）\n'
              '• 免责声明\n\n'
              'v3.0 — 体验升级\n'
              '• 搜索增强：热门搜索词 + 搜索历史记录（可清除）\n'
              '• 首次引导页：4页滑动引导，了解主要功能\n'
              '• 建议书支持复制文字、返回修改表单\n'
              '• 费率浏览器：快捷年龄标签（18/30/40/50/60岁）\n'
              '• 下拉刷新首页数据\n'
              '• 设置页操作即时反馈提示\n'
              '• PDF阅读器加载失败重试\n'
              '• 结果页支持长按复制（搜索、费率）\n'
              '• 收藏空态引导文案\n'
              '• 对比页多列滚动提示\n'
              '• 架构重构：公共组件库 + 统一数据加载 + 费率计算器模块化\n'
              '• 费率引擎完整单元测试覆盖'),
          const SectionHeader(title: '免责声明'),
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(border: Border(left: BorderSide(color: Colors.red[300]!, width: 3))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _disclaimerItem('1', '本应用仅供学习产品使用，不得用于展业销售！销售产品应当使用公司标准的产品说明，请充分利用"平安E行销网"或"口袋E行销"。'),
                  const SizedBox(height: 8),
                  _disclaimerItem('2', '由于市场因素或公司策略等原因，公司经常调整产品相关内容，本应用未设自动更新机制，请注意辨别，以免误导客户，由此造成的后果作者不承担任何直接或间接的责任。'),
                  const SizedBox(height: 8),
                  _disclaimerItem('3', '同业产品数据来源于互联网公开资讯，作者未逐一核实，且同业产品也会经常调整，请使用者自行甄别，不便之处敬请谅解。'),
                  const SizedBox(height: 8),
                  _disclaimerItem('4', '由于国家关于AI方面有特别规定，本应用已删除所有AI相关功能。有意愿交流者欢迎提供想法，但需确保合法合规。'),
                  const SizedBox(height: 8),
                  _disclaimerItem('5', '解释权归作者。为避免不必要的麻烦，请不要随意传播本应用。'),
                ],
              ),
            ),
          ),
          const SectionHeader(title: '作者信息'),
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoRow(label: '作者', value: '何克霖'),
                  InfoRow(label: '联系邮箱', value: 'hkl2002315@163.com'),
                  InfoRow(label: '所在地', value: '福建龙岩'),
                  InfoRow(label: '编制日期', value: '2026.07.02'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _navGuide(String label, IconData icon, String desc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 20, color: AppTheme.primaryGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(desc, style: const TextStyle(fontSize: 13, color: AppTheme.darkText, height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureGuide(String title, String desc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppTheme.primaryGreen, borderRadius: BorderRadius.circular(8)),
                child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white)),
              ),
            ]),
            const SizedBox(height: 8),
            Text(desc, style: const TextStyle(fontSize: 13, color: AppTheme.darkText, height: 1.5)),
          ],
        ),
      ),
    );
  }

  Widget _bullet(String text) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('• ', style: TextStyle(color: AppTheme.primaryGreen, fontSize: 14)),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppTheme.darkText, height: 1.4))),
        ]),
      ),
    );
  }

  Widget _disclaimerItem(String num, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2, right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(color: Colors.red[100], borderRadius: BorderRadius.circular(3)),
          child: Text(num, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red[700])),
        ),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.darkText, height: 1.5))),
      ],
    );
  }
}
