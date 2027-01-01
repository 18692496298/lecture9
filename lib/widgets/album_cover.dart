import 'package:flutter/material.dart';

import '../models/album.dart';

/// 首页宫格和详情页顶部共用这一个封面。
/// Hero 过渡要求两边「长得一样」，所以抽成一个组件，不然改一处忘一处就对不上了。
class AlbumCover extends StatelessWidget {
  const AlbumCover({
    super.key,
    required this.album,
    this.height = 140,
    this.radius = 16,
    this.iconSize = 44,
  });

  final Album album;
  final double height;
  final double radius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: album.colors,
        ),
        boxShadow: [
          BoxShadow(
            color: album.colors.last.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Icon(album.icon, size: iconSize, color: Colors.white),
      ),
    );
  }
}
