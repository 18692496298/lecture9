import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lecture9/pages/pulse_page.dart';

/// 这两条用例就是第六节「修复后验证」里跑的脚本：
/// 修复前它们都会红，修复后必须都是绿的。
void main() {
  // 缺陷 1：ticker 没关。修复后退出页面不该有任何异常。
  testWidgets('退出页面时呼吸灯的 ticker 已经被 dispose', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PulsePage()));
    await tester.pump(const Duration(milliseconds: 300));

    // 把整棵树换掉，相当于用户点了返回，_PulsePageState 会被 dispose。
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('上一页'))),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
  });

  // 缺陷 2：setState after dispose。加载到一半返回，剩下的 setState 必须被 mounted 挡住。
  testWidgets('加载中途返回不会再 setState after dispose', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PulsePage()));
    await tester.tap(find.text('开始加载（1.6s）'));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('上一页'))),
    );
    await tester.pump(const Duration(seconds: 3));

    expect(tester.takeException(), isNull);
  });

  // 顺带把正常流程也钉住：四段各 400ms，进度按 25% 一档走。
  testWidgets('假加载按 25% 步进，结束后按钮恢复可用', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PulsePage()));

    await tester.tap(find.text('开始加载（1.6s）'));
    await tester.pump();
    expect(find.text('进度：0%'), findsOneWidget);
    expect(find.text('加载中…'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('进度：25%'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('进度：50%'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('进度：100%'), findsOneWidget);

    // 最后一帧之后再 pump 一次，让 _loading 的 setState 落地。
    await tester.pump();
    expect(find.text('开始加载（1.6s）'), findsOneWidget);
    expect(find.text('完成的轮次：1'), findsOneWidget);
  });
}
