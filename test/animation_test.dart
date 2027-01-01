import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lecture9/data/albums.dart';
import 'package:lecture9/pages/album_page.dart';
import 'package:lecture9/pages/home_page.dart';
import 'package:lecture9/widgets/album_tile.dart';

/// 动画这块没法「看」，就用断言把行为钉住：
/// Hero tag 唯一、过渡不报异常、隐式动画真的在中间帧上停过。
void main() {
  testWidgets('首页宫格的 Hero tag 唯一，一个不重复', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    final tags = tester
        .widgetList<Hero>(find.byType(Hero))
        .map((hero) => hero.tag)
        .toList();

    expect(tags, hasLength(kAlbums.length));
    expect(tags.toSet(), hasLength(tags.length));
    expect(tags, contains('album-cover-a1'));
  });

  testWidgets('点封面进详情页：Hero 过渡不报 tag 冲突，落地是同一张封面', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    final tile = find.byKey(const ValueKey('album-tile-a1'));
    await tester.ensureVisible(tile);
    await tester.pump();
    await tester.tap(tile);

    // 过渡进行到一半，这时候如果两个页面有同名 tag 就会直接抛异常。
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    expect(find.byType(AlbumPage), findsOneWidget);
    final detailHero = tester.widget<Hero>(find.byType(Hero));
    expect(detailHero.tag, AlbumTile.heroTagOf(kAlbums.first));
    expect(find.text('月光码头'), findsWidgets);
  });

  testWidgets('TweenAnimationBuilder：播放量从 0 滚到 12.8 万', (tester) async {
    await tester.pumpWidget(MaterialApp(home: AlbumPage(album: kAlbums.first)));

    // 第一帧还没开始动，显示 0。
    expect(find.text('播放 0'), findsOneWidget);

    // 走到 300ms，数字应该已经涨了一段，但还没到终点。
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('播放 12.8 万'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('播放 12.8 万'), findsOneWidget);
  });

  testWidgets('AnimatedContainer / AnimatedOpacity：播放状态切换时中途有过渡', (tester) async {
    await tester.pumpWidget(MaterialApp(home: AlbumPage(album: kAlbums.first)));

    final barFinder = find.byKey(const Key('play-bar'));
    final lyricFinder = find.byKey(const Key('lyric-panel'));

    // 未播放：条很细，歌词很淡。
    expect(tester.getSize(barFinder).height, moreOrLessEquals(6, epsilon: 0.1));
    expect(tester.widget<AnimatedOpacity>(lyricFinder).opacity, 0.25);

    await tester.tap(find.byKey(const Key('play-button')));
    await tester.pump();
    // 350ms 的动画刚走一半，高度应该落在 6 和 14 之间——这就是「隐式动画在插值」。
    await tester.pump(const Duration(milliseconds: 175));
    final midHeight = tester.getSize(barFinder).height;
    expect(midHeight, greaterThan(6));
    expect(midHeight, lessThan(14));

    await tester.pumpAndSettle();
    expect(tester.getSize(barFinder).height, moreOrLessEquals(14, epsilon: 0.1));
    expect(tester.widget<AnimatedOpacity>(lyricFinder).opacity, 1);
  });
}
