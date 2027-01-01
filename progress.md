# 进度报告九 · 动画、调试与质量

**年级专业**：计算机科学与技术 2025 级　**学号**：20251060066　**姓名**：姚文婷　**提交周**：第 11 周
**作业**：课堂作业九 · 案例复现 animate_debug + 动画改造
**代码仓库**：https://github.com/18692496298/lecture9

---

## 一、任务理解

这次作业的重点不是「写出好看的动画」，而是**先写出会出错的动画，再把它查出来**。案例 `animate_debug` 给的就是一份带缺陷的工程，
验收口径写得很直白：问题修复要有分析、动画要流畅、`flutter analyze` 不能有 error。所以我把它拆成四件事：

| 序号 | 要求 | 我理解的验收标准 |
|---|---|---|
| 1 | 两处问题定位报告 | 症状 → 用工具看到什么 → 根因 → 怎么改 → 改完用什么证明好了，五段齐全，报错原文要贴真的 |
| 2 | 动画改造（隐式动画 + Hero） | 页面切换里有 Hero 共享元素过渡；另外至少一处隐式动画（`AnimatedContainer` / `AnimatedOpacity` / `TweenAnimationBuilder`） |
| 3 | `flutter analyze` 清零 | `No issues found!`，不只是 0 error，连 info 也不能留 |
| 4 | AI 使用标注 | 哪一段用了 AI、我提了什么要求、我怎么验证的，一条一条列出来 |

官方没有直接发缺陷工程源码，所以按要求自己走「先写缺陷版 → 定位修复」这条路，缺陷版代码要点、症状、修复 diff 都留在报告里。

## 二、环境与工具

- 系统：Windows 11；Flutter 3.35.5（stable）、Dart 3.9.2（`flutter --version` 实测）
- 编辑器 / AI：TraeCode（Trae CN，内置 AI 助手）
- 目标平台：Web（`flutter build web`）为主，`flutter run -d windows` 也能跑
- 依赖镜像：`storage.flutter-io.cn`（`FLUTTER_STORAGE_BASE_URL` / `PUB_HOSTED_URL`）
- 验证手段：
  - `flutter analyze` 看静态问题
  - `flutter test` 用 `tester.takeException()` 抓运行期断言（这是本次抓两个缺陷的主力工具，因为 `analyze` 根本看不见这两类问题）
  - 临时用例 + `debugPrint` 打异常对象，把报错原文抄进报告
  - `flutter build web` 确认真能打包

## 三、实现过程

1. `flutter create --platforms=android,web,windows --project-name lecture9 lecture9` 建工程，删掉默认的计数器模板和 `test/widget_test.dart`。
2. 先写**缺陷版** `lib/pages/pulse_page.dart`：
   - 呼吸灯：`AnimationController(vsync: this, duration: 1200ms)..repeat(reverse: true)` + `Tween(0.86→1.06)` + `CurvedAnimation(easeInOut)`，外面套 `ScaleTransition`；
   - 假加载：`for (step = 1..4) { await Future.delayed(400ms); setState(() => _progress = step / 4); }`，一共 1.6 秒；
   - 这一版**故意**不写 `dispose()`，异步回来也**故意**不判 `mounted`。
3. 写临时复现用例 `test/_scratch_repro_test.dart`，两条：进页面再换掉整棵树、加载到 500ms 时换掉整棵树，`debugPrint` 打出 `tester.takeException()`。
   跑出来的真实结果记在第六节，然后删掉临时文件（这文件只是取证用的，不该进仓库）。
4. 按报错修两处：补 `dispose()`、`await` 后面加 `if (!mounted) return;`，同时把复现用例改写成正式用例 `test/pulse_page_test.dart`（3 条，含正常流程的 25% 步进）。
5. 做动画改造：加 `models/album.dart`、`data/albums.dart`（6 张相册）、`widgets/album_cover.dart`（Hero 两端共用）、`widgets/album_tile.dart`（宫格格子 + `heroTagOf`）、`pages/album_page.dart`（Hero 目标 + 三处隐式动画），首页加宫格。
6. 补 `test/animation_test.dart` 四条：Hero tag 唯一、过渡中途不抛异常、`TweenAnimationBuilder` 首帧 0 终点 12.8 万、`AnimatedContainer` 中途高度落在 6~14 之间。
7. `flutter analyze` 从 1 条 info（`unnecessary_overrides`，空的 `dispose()`）清到 `No issues found!`；`flutter test` 7 条全绿；`subst X:` 后在 `X:\lecture9` 跑 `flutter build web` 通过。
8. 三次提交，信息与步骤一一对应。

## 四、关键代码

### (1) 缺陷版的两处代码（修复前）

```dart
class _PulsePageState extends State<PulsePage> with SingleTickerProviderStateMixin {
  late final AnimationController _breathe;

  @override
  void initState() {
    super.initState();
    _breathe = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
  }
  // 缺陷 1：这里整个 dispose() 都没写，Ticker 一直挂在 mixin 上

  Future<void> _startLoading() async {
    setState(() { _loading = true; _progress = 0; });
    for (var step = 1; step <= 4; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      setState(() => _progress = step / 4);   // 缺陷 2：没判 mounted
    }
  }
}
```

### (2) 修复后的 diff

```diff
   late final Animation<double> _scale;
+
+  // 走的时候把 controller 关掉，不然 Ticker 泄漏，页面销毁时还会断言失败
+  @override
+  void dispose() {
+    _breathe.dispose();
+    super.dispose();
+  }

   Future<void> _startLoading() async {
     for (var step = 1; step <= 4; step++) {
       await Future<void>.delayed(const Duration(milliseconds: 400));
+      // await 回来页面可能已经没了，先看看还在不在
+      if (!mounted) {
+        return;
+      }
       setState(() => _progress = step / 4);
     }
+    if (!mounted) {
+      return;
+    }
     setState(() { _loading = false; _finishedRounds++; });
   }
```

`dispose()` 的调用顺序是先 `_breathe.dispose()` 后 `super.dispose()`，反过来的话 mixin 会先检查 Ticker 状态，照样报错。

### (3) Hero tag 只用 id 拼，不用标题也不用下标

```dart
static String heroTagOf(Album album) => 'album-cover-${album.id}';

// 宫格和详情页两端都是这一句，tag 不可能对不上
Hero(tag: AlbumTile.heroTagOf(album), child: AlbumCover(album: album))
```

用标题拼 tag 的风险：两张同名相册就撞车；用下标的风险：列表顺序一变，tag 和内容就错位。
id 是数据自带的唯一键，最稳。

### (4) 三处隐式动画（详情页，全程没有手写 controller）

```dart
// 播放量从 0 滚到真实值
TweenAnimationBuilder<double>(
  tween: Tween<double>(begin: 0, end: album.plays.toDouble()),
  duration: const Duration(milliseconds: 1400),
  curve: Curves.easeOutCubic,
  builder: (context, value, _) => Text('播放 ${_formatPlays(value)}'),
)

// 播放时进度条从 6 长到 14，外面套固定 20 高，变粗不会撑破
AnimatedContainer(
  duration: const Duration(milliseconds: 350),
  curve: Curves.easeOut,
  height: _playing ? 14 : 6,
  width: double.infinity,
  decoration: BoxDecoration(
    color: _playing ? scheme.primary : scheme.primary.withValues(alpha: 0.35),
    borderRadius: BorderRadius.circular(_playing ? 7 : 3),
  ),
)

// 歌词淡入淡出，占位不变所以不跳
AnimatedOpacity(
  duration: const Duration(milliseconds: 300),
  opacity: _playing ? 1 : 0.25,
  child: Container(...),
)
```

隐式动画的好处是**不用管 `dispose`**，这几个组件的 controller 由框架内部持有、随组件销毁自动回收，
这正好和缺陷 1 形成对照：手写 `AnimationController` 才需要自己收尾。

## 五、检查点结果

- [x] 两处问题定位报告齐全（症状 → 定位过程 → 根因 → 修法 → 修后验证，见第六节 6.1 / 6.2），报错原文是跑出来的
- [x] 每个缺陷都有对应用例，且**修复前红、修复后绿**（`test/pulse_page_test.dart` 第 1、2 条）
- [x] Hero 过渡：首页宫格 → 详情页顶部封面，tag 用 id 拼，两端共用 `AlbumCover`
- [x] 隐式动画三处：`TweenAnimationBuilder`（播放量）、`AnimatedContainer`（进度条）、`AnimatedOpacity`（歌词）
- [x] `flutter analyze`：`No issues found!`（清掉了 1 条 `unnecessary_overrides` info）
- [x] `flutter test`：7 条全绿（pulse 3 条 + animation 4 条）
- [x] `flutter build web`：`√ Built build\web`（在 `X:\lecture9` 里构建，原因见 6.3）
- [x] 三次提交：脚手架（含缺陷）/ 修复 / 动画改造，`git log --oneline` 三条

## 六、问题与调试（两处问题定位报告）

### 6.1 缺陷一：退出页面时报 `was disposed with an active Ticker`

**症状**
在「呼吸灯 + 假加载」页（呼吸灯正在循环）按返回，页面已经退出了，控制台却红屏，并且在 `flutter test` 里表现为用例直接失败：

```
_PulsePageState#89eed(ticker active) was disposed with an active Ticker.
_PulsePageState created a Ticker via its SingleTickerProviderStateMixin, but at the time
dispose() was called on the mixin, that Ticker was still active. The Ticker must be
disposed before calling super.dispose().
Tickers used by AnimationControllers should be disposed by calling dispose() on the
AnimationController itself. Otherwise, the ticker will leak.
The offending ticker was:
  Ticker(created by _PulsePageState#89eed)
...
An animation is still running even after the widget tree was disposed.
```

**定位过程**
1. 第一反应是翻 `flutter analyze`——结果是 `No issues found`。说明这不是语法/类型问题，是运行期断言，静态检查天然看不见。
2. 看报错第一行就点了名：`_PulsePageState(ticker active) was disposed with an active Ticker`。
   调出栈顶是 `TickerProviderStateMixin.dispose` 里的断言，也就是「mixin 销毁那一刻 Ticker 还活着」。
3. 回到代码里数动画：这一页只有一个 `AnimationController _breathe`，`vsync: this`（对应 `SingleTickerProviderStateMixin`），
   并且用了 `..repeat(reverse: true)`——**无限循环**，不像一次性动画那样跑完自己停。
4. 再看 `_PulsePageState`：`initState` 里建了 controller，`build` 里用 `ScaleTransition` 消费它，**全类没有 `dispose()`**。
   拿临时用例验证：进页面 → `pumpWidget` 换成别的页面（等价于 pop 后 State 被销毁）→ `pump` 1 秒 → `takeException()` 拿到了上面那段。
   删掉 `repeat` 改成一次性 `forward()` 再跑，报错消失——这一步把「无限循环」这个必要条件也确认了。

**根因**
`AnimationController` 持有一个由 `SingleTickerProviderStateMixin` 创建的 `Ticker`。`repeat()` 会让 Ticker 永远处于 active 状态。
`State.dispose()` 没调 `_breathe.dispose()`，于是 Ticker 既没被停掉也没被释放：轻则内存/Ticker 泄漏（每进一次这页多一个 Ticker），
重则就触发上面那条断言红屏。

**修法**
补 `dispose()`，先关 controller 再 `super.dispose()`：

```dart
@override
void dispose() {
  _breathe.dispose();
  super.dispose();
}
```

**修后验证**
- `test/pulse_page_test.dart` 第 1 条：进页面 → 换掉整棵树 → `expect(tester.takeException(), isNull)`。
  修复前这条用例红（就是上面那段报错），修复后绿。
- 手动：`flutter run` 里进这页、停留几秒、返回，控制台干净；反复进出 10 次没有累积告警。

### 6.2 缺陷二：加载中途返回报 `setState() called after dispose()`

**症状**
点「开始加载（1.6s）」以后立刻按返回，控制台：

```
The following assertion was thrown running a test:
setState() called after dispose(): _PulsePageState#582ae(lifecycle state: defunct, not mounted, ...
This error happens if you call setState() on a State object for a widget that no longer
appears in the tree ... can occur when code calls setState() from a timer or an animation callback.
The preferred solution is to cancel the timer or stop listening to the animation in the
dispose() ... or check mounted before calling setState() ...
#0      State.setState.<anonymous closure> (package:flutter/src/widgets/framework.dart:1163:9)
#1      State.setState (package:flutter/src/widgets/framework.dart:1198:6)
```

**定位过程**
1. 这个报错一开始是被 6.1 挡住的：ticker 断言先抛，用例在更早的地方就红了，`takeException()` 拿到的是 ticker 那条。
   把 6.1 修掉（补 `dispose()`）之后再跑，第二个异常才浮出来——所以报告里两个缺陷是**按发现顺序**写的。
2. 读报错正文：它自己给了三种可能（timer / 动画回调 / 另一个对象持有引用）。这一页没有 timer，呼吸灯的回调也没有 `setState`
   （`ScaleTransition` 靠 `AnimatedWidget` 自己重建），剩下唯一在 `await` 之后 `setState` 的就是 `_startLoading()`。
3. 在 `_startLoading()` 的 `await` 后面加一行 `debugPrint('mounted=$mounted')`，复现时打出 `mounted=false`，
   说明 await 期间页面已经被 pop 了，State 进入了 `defunct`。
4. 时间线也对得上：按钮点下去先 `setState(_loading=true)`，然后 400ms × 4 段；用户点返回大概在 200~500ms，
   落在第一段和第三段之间，所以后面几次 `setState` 全都打在已销毁的 State 上。

**根因**
`Future.delayed` 的等待期里，页面随时可能被 pop、State 被 dispose。`setState` 没有确认「我还在树上」就直接改状态，
Framework 的 `setState` 在 `_debugLifecycleState == defunct` 时会抛断言（release 模式下不抛，但状态写入毫无意义，还会拖住对象无法回收）。

**修法**
每个异步间隙之后都先看 `mounted`：

```dart
for (var step = 1; step <= 4; step++) {
  await Future<void>.delayed(const Duration(milliseconds: 400));
  if (!mounted) {
    return;              // 页面没了就直接收手，后面的步骤也别再跑了
  }
  setState(() => _progress = step / 4);
}
if (!mounted) {
  return;
}
setState(() { _loading = false; _finishedRounds++; });
```

注意结尾那次 `setState` 也要有守卫——只加循环里那一处是不够的，最后一次 `setState` 同样在 await 之后。

**修后验证**
- `test/pulse_page_test.dart` 第 2 条：点加载 → pump 500ms → 换掉整棵树 → pump 3 秒 → `takeException()` 为 null。
  修复前红（defunct 断言），修复后绿。
- 第 3 条用例顺带保证修复没把正常流程改坏：进度 0% → 25% → 50% → 100%，结束按钮恢复「开始加载（1.6s）」，轮次变 1。
- 手动：连续点加载 5 次、中途返回 3 次，控制台无异常，`完成的轮次` 计数只在真正跑完时 +1。

### 6.3 其他小问题

**① `flutter build web` 报 `ink_sparkle.frag` 写不出来。**
`flutter analyze` / `flutter test` 都正常，只有 shader 编译这一步报
`Could not write file to ...\build\web\assets\shaders/ink_sparkle.frag`。
`subst X: "D:\姚文婷\作业文件夹"` 映射成英文盘符后，在 `X:\lecture9` 里直接 `flutter build web` 就 `√ Built build\web`。
结论：impellerc 对非 ASCII 路径的兼容问题，不是代码问题，提交仍然在真实路径做。

**② 空的 `dispose()` 被 lint 抓。**
缺陷版一开始留了个只有 `super.dispose();` 的空 `dispose()`，`flutter analyze` 报
`info - Unnecessary override - unnecessary_overrides`。索性把这个空壳删掉（缺陷版的「忘记 dispose」表现得更纯粹），
修复时再正经加回来，`analyze` 就清零了。

## 七、独立研究（选做，只做了很小一块）

**中间帧采样：怎么证明「隐式动画真的在插值」，而不是一帧跳到终点。**
肉眼在浏览器里看 300ms 的淡入很容易看漏，测试里 `pumpAndSettle()` 又会直接跳过中间过程。
我的办法是**只推进一半时长**再取样：

```dart
await tester.tap(find.byKey(const Key('play-button')));
await tester.pump();                                  // 让点击引起的 setState 生效
await tester.pump(const Duration(milliseconds: 175)); // 350ms 动画的一半
final midHeight = tester.getSize(find.byKey(const Key('play-bar'))).height;
expect(midHeight, greaterThan(6));   // 起点 6
expect(midHeight, lessThan(14));     // 终点 14
```

取到的中间高度落在 6 与 14 之间，说明值确实是一帧一帧插出来的。
同一条思路也用在 `TweenAnimationBuilder` 上：`pump(300ms)` 时断言 `播放 12.8 万`（终点值）**还没出现**，`pumpAndSettle()` 之后才出现。
结论：想验证动画，要么采中间帧，要么断言「终点还不能出现」，`pumpAndSettle` 单独用会把动画过程整个跳过去。

**没做的部分**：帧率分析（需要真机开 DevTools 的 Performance 面板录 timeline），和有/无 `child` 参数时 `AnimatedBuilder` 的重建次数对比，
这次时间不够，没在工程里落地，只在本报告里申请留下。

## 八、AI 使用记录

| # | 使用点 | 我提的要求 | 我怎么验证的 |
|---|---|---|---|
| 1 | 工程脚手架、目录划分 | 建 lecture9，pages / widgets / models / data 分开 | `flutter pub get` 通过，`flutter analyze` 0 issue |
| 2 | 缺陷版 `pulse_page.dart` | 「造两个真能复现的缺陷：无限循环 controller 不 dispose；异步 setState 不判 mounted」 | 临时用例跑出真实报错原文（6.1 / 6.2 里贴的就是），再删掉临时文件 |
| 3 | 修复方案与 diff | 「dispose 放在 super 之前」「每个 await 之后都判 mounted」 | 修复前后各跑一次 `flutter test`：修复前 2 条红，修复后 7 条全绿 |
| 4 | Hero + 隐式动画改造 | 封面抽共用组件、tag 用 id 拼、详情页三种隐式动画 | `animation_test.dart` 断言 tag 唯一、过渡中途 `takeException()` 为 null、进度条中间帧 6<mid<14 |
| 5 | 文档骨架 | 按十节模板给提纲 | 文中所有输出（analyze / test / build / git）都是本机真实结果，没有编造 |

值得说一句：6.1 的报错是我先自己想的两个「可能的缺陷」里挑出来真去跑的那个，跑出来才知道第二处
`setState after dispose` 只有把 ticker 修掉才会露头——这个先后顺序不是文字推出来的，是跑出来的。

## 九、自评

| 评分点 | 自评 | 依据 |
|---|---|---|
| 两处问题定位报告 | 完成 | 5 段齐全、报错原文真实、两处都有「修复前红 / 修复后绿」的用例证据 |
| 动画流畅 | 基本达到 | Hero 两端共用组件，`tag` 用 id；三处隐式动画时长 300~1400ms，曲线都给了，没有一处 `setState` 驱动动画，也没有在 `build` 里新建 controller |
| `analyze` 清零 | 完成 | `No issues found!`（含 `info` 级别） |
| AI 使用标注 | 完成 | 第八节 5 条，每条都写了验证方式 |
| 可运行 / 提交规范 | 完成 | 7 条测试全绿、`flutter build web` 通过、三次提交信息与步骤对应 |

扣分风险：帧率分析没做；`shots/` 截图另行补充，本报告暂时没有视觉证据，答辩时需要现场演示。

## 十、一句话收获与下一步

**一句话**：`flutter analyze` 静默不代表没问题——这次两个缺陷全靠「真跑 + `takeException()` 抓原文」才现形，
而 `AnimationController` 只要用了 `repeat`，`dispose()` 就是硬性债，隐式动画则把这个债交给了框架。

**下一步**：
1. 把 `shots/` 补齐：缺陷版红屏、修复后控制台、Hero 过渡中间帧三张图；
2. 补 6.1 里提到的 rebuild 次数对比实验（`AnimatedBuilder` 加 / 不加 `child`），顺便用 DevTools 录一次 timeline 看帧率；
3. 想把「假加载」换成真的 `http` 请求 + `FutureBuilder`，把这个 `mounted` 守卫的套路用到真异步上。
