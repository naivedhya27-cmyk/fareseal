import '../app/api_error.dart';

/// Lets one address call [limit] times per [window].
class RateLimit {
  RateLimit(this.limit, this.window, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final int limit;
  final Duration window;
  final DateTime Function() _now;
  final _calls = <String, List<DateTime>>{};

  void check(String key) {
    final now = _now();
    final since = now.subtract(window);
    if (_calls.length > 5000) {
      _calls.removeWhere((_, v) => v.last.isBefore(since));
    }
    final recent = _calls.putIfAbsent(key, () => [])
      ..removeWhere((t) => t.isBefore(since));
    if (recent.length >= limit) {
      throw const ApiError(
        429,
        'slow_down',
        'Too many tries from here. Wait a few minutes.',
      );
    }
    recent.add(now);
  }
}
