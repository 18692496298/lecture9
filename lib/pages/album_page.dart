import 'package:flutter/material.dart';

import '../models/album.dart';
import '../widgets/album_cover.dart';
import '../widgets/album_tile.dart';

/// 相册详情页。三处隐式动画 + 一处 Hero：
///   Hero           封面从首页宫格飞过来（tag 两边一致）
///   TweenAnimationBuilder 播放量从 0 滚到真实值
///   AnimatedContainer      播放时进度条变粗
///   AnimatedOpacity        歌词随播放状态亮起来
/// 这一页没写任何 AnimationController，全是隐式动画自己管自己。
class AlbumPage extends StatefulWidget {
  const AlbumPage({super.key, required this.album});

  final Album album;

  @override
  State<AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<AlbumPage> {
  bool _playing = false;

  String _formatPlays(double value) {
    if (value >= 10000) {
      return '${(value / 10000).toStringAsFixed(1)} 万';
    }
    return value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(album.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Hero(
            tag: AlbumTile.heroTagOf(album),
            child: AlbumCover(
              album: album,
              height: 180,
              radius: 20,
              iconSize: 60,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            album.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            album.artist,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 10),
          // 隐式动画 1：进页面时数字从 0 滚上来，1400ms，缓出曲线。
          TweenAnimationBuilder<double>(
            key: const Key('plays-count'),
            tween: Tween<double>(begin: 0, end: album.plays.toDouble()),
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Text(
                '播放 ${_formatPlays(value)}',
                style: TextStyle(fontSize: 15, color: scheme.primary),
              );
            },
          ),
          const SizedBox(height: 20),
          // 隐式动画 2：播放时进度条从 6 长到 14。
          // 外面套一个固定 20 高的 SizedBox，变粗变细都不会撑破布局。
          SizedBox(
            height: 20,
            child: Center(
              child: AnimatedContainer(
                key: const Key('play-bar'),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
                height: _playing ? 14 : 6,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _playing ? scheme.primary : scheme.primary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(_playing ? 7 : 3),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // 隐式动画 3：歌词随播放状态淡入淡出，占位不变，所以不会跳。
          AnimatedOpacity(
            key: const Key('lyric-panel'),
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            opacity: _playing ? 1 : 0.25,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(album.lyric),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('play-button'),
            onPressed: () => setState(() => _playing = !_playing),
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
            label: Text(_playing ? '暂停' : '播放'),
          ),
          const SizedBox(height: 10),
          Text(
            '返回首页看封面是不是「飞」回去的（Hero）。',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
