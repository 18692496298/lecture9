import 'package:flutter/material.dart';

import 'pulse_page.dart';

/// 首页：把这一课要做的几个实验列出来，点进去就能跑。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('animate_debug')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              '课堂作业九 · 动画、调试与质量',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ),
          _EntryCard(
            icon: Icons.bug_report_outlined,
            title: '缺陷现场：呼吸灯 + 假加载',
            subtitle: '两个已知缺陷都在这一页，修复前的版本',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PulsePage()),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
