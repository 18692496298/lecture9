import 'package:flutter/material.dart';

import '../models/album.dart';

/// 六张模拟相册。id 唯一，Hero tag 就靠它拼。
const List<Album> kAlbums = [
  Album(
    id: 'a1',
    title: '月光码头',
    artist: '林一川',
    plays: 128400,
    colors: [Color(0xFF5C6BC0), Color(0xFF26C6DA)],
    icon: Icons.nightlight_round,
    lyric: '海浪把月光揉碎在码头的台阶上',
  ),
  Album(
    id: 'a2',
    title: '早班地铁',
    artist: '周小野',
    plays: 96750,
    colors: [Color(0xFFFF8A65), Color(0xFFFFD54F)],
    icon: Icons.subway_outlined,
    lyric: '第七节车厢里有人在背单词',
  ),
  Album(
    id: 'a3',
    title: '旧城区',
    artist: '莫北',
    plays: 43200,
    colors: [Color(0xFF8D6E63), Color(0xFFBCAAA4)],
    icon: Icons.location_city_outlined,
    lyric: '拆迁公告贴了三年还没撕掉',
  ),
  Album(
    id: 'a4',
    title: '空调外机',
    artist: 'Kiko',
    plays: 215600,
    colors: [Color(0xFF26A69A), Color(0xFF66BB6A)],
    icon: Icons.ac_unit_outlined,
    lyric: '整栋楼都在替夏天哼一个调子',
  ),
  Album(
    id: 'a5',
    title: '自习室四点',
    artist: '无名',
    plays: 78900,
    colors: [Color(0xFF7E57C2), Color(0xFFAB47BC)],
    icon: Icons.menu_book_outlined,
    lyric: '灯管嗡嗡响，笔尖不敢停',
  ),
  Album(
    id: 'a6',
    title: '雨落在伞骨上',
    artist: '陈迟',
    plays: 154300,
    colors: [Color(0xFF42A5F5), Color(0xFF5C6BC0)],
    icon: Icons.umbrella_outlined,
    lyric: '伞骨把雨声分成六份',
  ),
];
