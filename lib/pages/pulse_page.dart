import 'package:flutter/material.dart';

/// 缺陷现场页。
///
/// 这一页把课堂案例里两个真实会出问题的地方都放进来了：
///   1. 呼吸灯是无限循环动画（repeat），离开页面时 controller 没有收尾；
///   2. 「开始加载」用 Future.delayed 假装网络请求，await 回来直接 setState，
///      没有先看页面还在不在。
/// 两个问题的现象和定位过程写在 progress.md 第五节。
class PulsePage extends StatefulWidget {
  const PulsePage({super.key});

  @override
  State<PulsePage> createState() => _PulsePageState();
}

class _PulsePageState extends State<PulsePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathe;
  late final Animation<double> _scale;

  bool _loading = false;
  double _progress = 0;
  int _finishedRounds = 0;

  @override
  void initState() {
    super.initState();
    _breathe = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.86, end: 1.06).animate(
      CurvedAnimation(parent: _breathe, curve: Curves.easeInOut),
    );
  }

  // 修复 1：走的时候把 controller 关掉。不关的话，Ticker 还挂在 TickerProvider
  // 上，页面一销毁就报 "was disposed with an active Ticker"，而且这个 ticker 会一直泄漏。
  @override
  void dispose() {
    _breathe.dispose();
    super.dispose();
  }

  /// 四段假的网络请求，每段 400ms，一共 1.6 秒。
  Future<void> _startLoading() async {
    if (_loading) {
      return;
    }
    setState(() {
      _loading = true;
      _progress = 0;
    });
    for (var step = 1; step <= 4; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      // 修复 2：await 回来的时候页面可能已经被 pop 掉了，mounted 为 false 就直接收手，
      // 否则下一行 setState 会抛 "setState() called after dispose()"。
      if (!mounted) {
        return;
      }
      setState(() => _progress = step / 4);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      _finishedRounds++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('呼吸灯 + 假加载')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            '呼吸灯（AnimationController + repeat(reverse: true)）',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Center(
            child: ScaleTransition(
              scale: _scale,
              child: Container(
                width: 140,
                height: 140,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF7C4DFF), Color(0xFF448AFF)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C4DFF).withValues(alpha: 0.35),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Text(
                  '呼吸中',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            '假加载（Future.delayed 模拟网络）',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text('进度：${(_progress * 100).round()}%'),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: _progress),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _loading ? null : _startLoading,
            icon: const Icon(Icons.cloud_download_outlined),
            label: Text(_loading ? '加载中…' : '开始加载（1.6s）'),
          ),
          const SizedBox(height: 8),
          Text(
            '完成的轮次：$_finishedRounds',
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),
          const Text(
            '试一下：点「开始加载」以后立刻按返回，观察控制台。',
            style: TextStyle(fontSize: 12, color: Colors.black45),
          ),
        ],
      ),
    );
  }
}
