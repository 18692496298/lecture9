# lecture9 · animate_debug（课堂作业九）

移动应用软件开发实训 · 第 11 周「动画、调试与质量」课堂作业。
按课堂案例 `animate_debug` 的路子做：先写出一份**真会报错**的动画示例，再用工具把问题一条条定位出来修掉，
最后把动画部分改造成「Hero 共享元素 + 隐式动画」。

## 一、工程里有什么

| 位置 | 内容 | 对应评分点 |
|---|---|---|
| `lib/pages/pulse_page.dart` | 缺陷现场：呼吸灯（`AnimationController.repeat`）+ 假加载（`Future.delayed`） | 两处问题定位报告的现场 |
| `lib/pages/album_page.dart` | 相册详情页：Hero 目标 + 三处隐式动画 | 动画改造 |
| `lib/pages/home_page.dart` | 首页：缺陷入口 + 相册宫格（Hero 源） | 动画改造 |
| `test/pulse_page_test.dart` | 3 条用例，把两处修复钉死 | 修后验证 |
| `test/animation_test.dart` | 4 条用例，验 Hero tag 唯一、过渡无异常、隐式动画真的在插值 | 修后验证 |
| `progress.md` | 进度报告（十节），含两处问题定位报告全文 | 报告 |
| `shots/` | 运行截图存放目录（图片另行补充） | 证据 |

## 二、缺陷与修复对照表

| # | 症状（先看到的现象） | 定位手段 | 根因 | 修法 | 修后验证 |
|---|---|---|---|---|---|
| 1 | 从「呼吸灯 + 假加载」页按返回，控制台红屏：`_PulsePageState#89eed(ticker active) was disposed with an active Ticker.` 后面还跟着 `An animation is still running even after the widget tree was disposed.` | 先看异常栈顶是 `TickerProviderStateMixin.dispose` 里的断言，再看 `_PulsePageState` 只 `with SingleTickerProviderStateMixin` 却没写过 `dispose()`；`flutter analyze` 不报（这不是语法错），只能靠 `flutter run` 的控制台 / `flutter test` 的 `tester.takeException()` 抓 | `_breathe` 用 `..repeat(reverse: true)` 一直占着 Ticker，`State.dispose()` 里没有 `_breathe.dispose()`，mixin 销毁时 Ticker 还是 active，于是断言失败，而且这个 Ticker 会跟着泄漏 | 补 `dispose()`：先 `_breathe.dispose()` 再 `super.dispose()` | `test/pulse_page_test.dart` 第 1 条用例：进页面 → 换掉整棵树 → `expect(tester.takeException(), isNull)` 通过（修复前这条用例红） |
| 2 | 点「开始加载」后马上按返回，控制台报 `setState() called after dispose(): _PulsePageState#582ae(lifecycle state: defunct, not mounted, ...)`，提示 `setState() from a timer or an animation callback` | 修完缺陷 1 之后这个异常才露出来（之前被 ticker 断言挡住）。在 `_startLoading()` 里 `await Future.delayed(400ms)` 之后直接 `setState`，用 `mounted` 打印发现 await 回来时已经是 `false` | 异步间隙里页面可能已经被 pop，State 变 defunct，`setState` 再触发就抛断言 | 每个 `await` 之后加 `if (!mounted) return;`，循环内和结尾都加 | `test/pulse_page_test.dart` 第 2 条用例：加载到 500ms 时把页面换掉，再 pump 3 秒，`takeException()` 为 null |

两条缺陷都是先在工程里**真实造出来**、跑出真实报错文本，再动手改的（报错原文见 `progress.md` 第六节）。

## 三、动画改造

**Hero（共享元素过渡）**
- 封面抽成共用组件 `lib/widgets/album_cover.dart`，首页宫格和详情页用的是同一个 widget，形状才对得上。
- tag 规则写在 `AlbumTile.heroTagOf(album)`：`'album-cover-${album.id}'`，用**相册 id** 而不是标题或下标，
  一页里 6 个封面 tag 天然不重复。重复 tag 会直接抛
  `There are multiple heroes that share the same tag within a subtree`，`test/animation_test.dart` 第 1、2 条用例守着这一点。

**隐式动画（详情页 `album_page.dart`，全程没有手写 controller）**
| 动画 | 用途 | 参数 |
|---|---|---|
| `TweenAnimationBuilder<double>` | 播放量从 0 滚到真实值 | 1400ms / `Curves.easeOutCubic` |
| `AnimatedContainer` | 播放时进度条 6 → 14 高、颜色变实、圆角跟着变 | 350ms / `Curves.easeOut` |
| `AnimatedOpacity` | 歌词面板 0.25 → 1 淡入 | 300ms / `Curves.easeInOut` |

三条都用固定高度的外壳兜住，动画过程中不会撑破布局（不会出现黄黑条）。

## 四、目录结构

```
lecture9/
├── lib/
│   ├── main.dart                 # AnimateDebugApp，MaterialApp
│   ├── data/albums.dart          # 6 张模拟相册
│   ├── models/album.dart         # Album 模型
│   ├── pages/
│   │   ├── home_page.dart        # 首页：缺陷入口 + 相册宫格（Hero 源）
│   │   ├── pulse_page.dart       # 缺陷现场页（两处已修复）
│   │   └── album_page.dart       # 相册详情（Hero 目标 + 三处隐式动画）
│   └── widgets/
│       ├── album_cover.dart      # Hero 两边共用的封面
│       └── album_tile.dart       # 宫格格子 + heroTagOf()
├── test/
│   ├── pulse_page_test.dart      # 缺陷修复验证（3 条）
│   └── animation_test.dart       # Hero / 隐式动画验证（4 条）
├── shots/                        # 截图目录（.gitkeep 占位）
├── README.md
└── progress.md
```

## 五、运行方式

```bash
flutter pub get
flutter run -d chrome        # 或 -d windows
flutter analyze              # 期望：No issues found!
flutter test                 # 期望：All tests passed!（7 条）
flutter build web            # 期望：√ Built build\web
```

> 路径含中文时 `flutter build web` 会在着色器阶段报
> `Could not write file to ...\shaders/ink_sparkle.frag`（impellerc 对非 ASCII 路径的已知问题）。
> 处理办法：`subst X: "D:\姚文婷\作业文件夹"`，然后在 `X:\lecture9` 里构建。
> `flutter analyze` / `flutter test` / `flutter run` 不受影响。

手点验证路线：
1. 首页点「呼吸灯 + 假加载」→ 看呼吸灯循环 → 点「开始加载」→ 400ms 时按返回 → 控制台应当干净，不再有红屏。
2. 回到首页点任意一张封面 → 封面从宫格「飞」到详情页顶部，标题栏同时滑入 → 播放量从 0 滚到真实值。
3. 点「播放」→ 进度条变粗、歌词亮起来（都是 300~350ms 的隐式动画）→ 返回首页，封面飞回原格子。

## 六、AI 使用标注

| # | 使用点 | 我提的要求 | 怎么验证的 |
|---|---|---|---|
| 1 | 工程脚手架 `flutter create`、目录划分 | 建 lecture9，拆成 pages/widgets/models/data | `flutter pub get` 通过，`flutter analyze` 0 issue |
| 2 | 缺陷版 `pulse_page.dart` | 「造两个真想复现的缺陷：ticker 不 dispose、异步 setState 不判 mounted」 | 先用临时用例跑出真实报错（`was disposed with an active Ticker` / `setState() called after dispose()`），文本抄进报告，再删掉临时用例 |
| 3 | 修复方案 | 「dispose 里先关 controller」「await 后判 mounted」 | 修复前后各跑一次 `flutter test`，修复前两条用例红、修复后 7 条全绿 |
| 4 | Hero + 隐式动画改造 | 封面抽共用组件、tag 用 id 拼、详情页用三种隐式动画 | `test/animation_test.dart` 断言 tag 唯一、过渡无异常、进度条中途高度在 6~14 之间 |
| 5 | README / progress 结构 | 按十节模板列提纲 | 内容逐条对着 `flutter analyze` / `flutter test` / `flutter build web` 的真实输出填，没有编造输出 |

AI 给的代码我都要过三关才留下：`flutter analyze` 静默、`flutter test` 全绿、chrome 里手点一遍关键交互。
第二处缺陷是在修完第一处之后才暴露出来的，这个先后顺序是我自己跑出来的，不是文字推演。

## 七、截图

`shots/` 目录留给运行截图（缺陷版红屏、修复后控制台、Hero 过渡中间帧），图片另行补充，工程里不放占位假图。
