import 'package:flutter/animation.dart';
import '../../../../core/constants/splash_durations.dart';

/// A single timeline includes both phases and the final 400 ms hold.
final class SplashAnimationController {
  SplashAnimationController({required TickerProvider vsync})
      : timeline =
            AnimationController(vsync: vsync, duration: SplashDurations.total);

  final AnimationController timeline;
  bool reducedMotion = false;
  final List<CurvedAnimation> _curves = [];

  Animation<double> interval(int start, int end,
      {Curve curve = Curves.easeOutCubic}) {
    final total =
        (reducedMotion ? SplashDurations.reducedTotal : SplashDurations.total)
            .inMilliseconds;
    final result = CurvedAnimation(
      parent: timeline,
      curve: Interval(start / total, end / total, curve: curve),
    );
    _curves.add(result);
    return result;
  }

  late Animation<double> reveal;
  late Animation<double> dim;
  late Animation<double> settle;
  late Animation<double> title;
  late Animation<double> wipe;
  late Animation<double> second;
  late Animation<double> introFade;

  void configure(bool reduced) {
    for (final curve in _curves) {
      curve.dispose();
    }
    _curves.clear();
    reducedMotion = reduced;
    timeline.duration =
        reduced ? SplashDurations.reducedTotal : SplashDurations.total;
    reveal = interval(reduced ? 0 : SplashDurations.revealStart,
        reduced ? SplashDurations.reducedRevealEnd : SplashDurations.revealEnd);
    dim = interval(SplashDurations.dimStart, SplashDurations.dimEnd);
    settle = reduced
        ? reveal
        : interval(SplashDurations.settleStart, SplashDurations.settleEnd);
    title = reduced
        ? reveal
        : interval(SplashDurations.titleStart, SplashDurations.titleEnd);
    wipe = reduced
        ? reveal
        : interval(SplashDurations.wipeStart, SplashDurations.wipeEnd,
            curve: Curves.linear);
    introFade = reduced
        ? interval(
            SplashDurations.reducedFadeStart, SplashDurations.reducedFadeEnd)
        : wipe;
    second = interval(
      reduced ? SplashDurations.reducedFadeEnd : SplashDurations.phaseTwoStart,
      reduced
          ? SplashDurations.reducedPhaseTwoEnd
          : SplashDurations.phaseTwoEnd,
    );
  }

  void dispose() {
    for (final curve in _curves) {
      curve.dispose();
    }
    timeline.dispose();
  }
}
