import 'package:flutter/material.dart';

/// 相册数据。字段都够简单，够 Hero 过渡用就行。
class Album {
  const Album({
    required this.id,
    required this.title,
    required this.artist,
    required this.plays,
    required this.colors,
    required this.icon,
    required this.lyric,
  });

  final String id;
  final String title;
  final String artist;

  /// 播放次数，详情页拿它做 TweenAnimationBuilder 的终点值。
  final int plays;

  /// 封面渐变色，两个色就够。
  final List<Color> colors;
  final IconData icon;

  /// 详情页里随播放状态淡入淡出的一行字。
  final String lyric;
}
