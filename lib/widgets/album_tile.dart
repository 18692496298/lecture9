import 'package:flutter/material.dart';

import '../models/album.dart';
import 'album_cover.dart';

/// 首页宫格里的一个小格子。Hero 的 tag 用相册 id 拼，保证一页里不会撞车。
class AlbumTile extends StatelessWidget {
  const AlbumTile({super.key, required this.album, required this.onTap});

  final Album album;
  final VoidCallback onTap;

  static String heroTagOf(Album album) => 'album-cover-${album.id}';

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('album-tile-${album.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: heroTagOf(album),
            child: AlbumCover(album: album),
          ),
          const SizedBox(height: 8),
          Text(
            album.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            album.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
