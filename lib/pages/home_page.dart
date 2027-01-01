import 'package:flutter/material.dart';

import '../data/albums.dart';
import '../models/album.dart';
import '../widgets/album_tile.dart';
import 'album_page.dart';
import 'pulse_page.dart';

/// 首页：两个入口。上面是缺陷现场，下面是做了 Hero + 隐式动画改造的相册。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _openAlbum(BuildContext context, Album album) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AlbumPage(album: album)),
    );
  }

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
          const _SectionTitle('① 缺陷现场'),
          _EntryCard(
            icon: Icons.bug_report_outlined,
            title: '呼吸灯 + 假加载',
            subtitle: '两个已定位并修复的缺陷都在这一页',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PulsePage()),
            ),
          ),
          const SizedBox(height: 8),
          const _SectionTitle('② 相册改造成果'),
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              '点封面进详情页：Hero 共享元素过渡，详情页里还有三处隐式动画。',
              style: TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.8,
            children: [
              for (final album in kAlbums)
                AlbumTile(
                  album: album,
                  onTap: () => _openAlbum(context, album),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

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
