import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:frosted_ui_kit/src/utils/frosted_performance.dart';
import 'package:material_ui/material_ui.dart';

/// Decides when drawing is too slow for the current amount of blur.
///
/// Collects raster times in windows of [windowSize] frames. A window is slow
/// when more than [slowShare] of its frames miss the frame budget.
class FrostedFrameBudget {
  /// Creates a budget for a display with the given [refreshRate].
  FrostedFrameBudget({
    double refreshRate = 60,
    this.windowSize = 60,
    this.slowShare = 0.2,
    this.warmUpFrames = 30,
  }) : assert(refreshRate > 0),
       assert(windowSize > 0),
       budget = Duration(microseconds: (1000000 / refreshRate).floor()),
       _skip = warmUpFrames;

  /// Longest raster time that still keeps up with the display.
  final Duration budget;

  /// Number of frames judged together.
  final int windowSize;

  /// Share of slow frames, from 0 to 1, that makes a window slow.
  final double slowShare;

  /// Frames ignored at the start and after every change, while caches warm up.
  final int warmUpFrames;

  int _skip;
  int _frames = 0;
  int _slow = 0;

  /// Adds one frame. Returns true when it completes a slow window.
  bool add(Duration raster) {
    if (_skip > 0) {
      _skip--;
      return false;
    }
    _frames++;
    if (raster > budget) _slow++;
    if (_frames < windowSize) return false;
    final isSlow = _slow / _frames > slowShare;
    _frames = 0;
    _slow = 0;
    if (isSlow) _skip = warmUpFrames;
    return isSlow;
  }
}

/// A [FrostedPerformance] scope that lowers the blur when frames are slow.
///
/// It starts at [initial] and steps down through [FrostedPerformance.full],
/// [FrostedPerformance.balanced] and [FrostedPerformance.lite] when the device
/// cannot keep up. It never steps back up, so the look does not flicker. Save
/// the value from [onChanged] and pass it as [initial] on the next start.
///
/// Debug builds are always slow, so frames are measured only in profile and
/// release builds.
///
/// ```dart
/// FrostedAutoPerformance(
///   child: MaterialApp(home: HomePage()),
/// )
/// ```
class FrostedAutoPerformance extends StatefulWidget {
  /// Creates the scope. Place it above [MaterialApp].
  const FrostedAutoPerformance({
    super.key,
    this.initial,
    this.onChanged,
    required this.child,
  });

  /// Starting configuration. Defaults to [FrostedPerformance.balanced] on
  /// Android and [FrostedPerformance.full] elsewhere.
  final FrostedPerformanceData? initial;

  /// Called with the new configuration after each step down.
  final ValueChanged<FrostedPerformanceData>? onChanged;

  /// The application.
  final Widget child;

  @override
  State<FrostedAutoPerformance> createState() => FrostedAutoPerformanceState();
}

/// State of [FrostedAutoPerformance].
class FrostedAutoPerformanceState extends State<FrostedAutoPerformance> {
  late FrostedPerformanceData _data =
      widget.initial ??
      (defaultTargetPlatform == TargetPlatform.android
          ? FrostedPerformance.balanced
          : FrostedPerformance.full);
  FrostedFrameBudget? _budget;

  /// The configuration in use.
  FrostedPerformanceData get data => _data;

  bool get _canLower => _data.blurEnabled && !_data.opaque;

  @override
  void initState() {
    super.initState();
    if (!kDebugMode && _canLower) {
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
    }
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  void _stop() {
    if (!kDebugMode) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!mounted) return;
    addRasterTimes(timings.map((timing) => timing.rasterDuration));
  }

  /// Feeds measured raster times. Exposed for tests.
  @visibleForTesting
  void addRasterTimes(Iterable<Duration> rasterTimes) {
    if (!_canLower) return;
    final budget = _budget ??= FrostedFrameBudget(refreshRate: _refreshRate());
    for (final raster in rasterTimes) {
      if (budget.add(raster)) {
        _lower();
        return;
      }
    }
  }

  double _refreshRate() {
    final rate = View.maybeOf(context)?.display.refreshRate ?? 60;
    return rate > 0 ? rate : 60;
  }

  void _lower() {
    final next = _data.blurScale > FrostedPerformance.balanced.blurScale
        ? FrostedPerformance.balanced
        : FrostedPerformance.lite;
    setState(() => _data = next);
    if (!_canLower) _stop();
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) =>
      FrostedPerformance.fromData(data: _data, child: widget.child);
}
