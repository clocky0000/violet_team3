/// Shared scale for time grid lines, labels, cards, and the current-time marker.
abstract final class TimetableGeometry {
  static const pixelsPerMinute = 100 / 30;
  static double position(num minute) => minute * pixelsPerMinute;
  static double duration(num minutes) => position(minutes);

  /// Keep half-hour labels and all booking boundaries on the same grid.
  static int gridInterval(int configuredInterval, Iterable<int> boundaries) {
    var interval = 30.gcd(configuredInterval > 0 ? configuredInterval : 15);
    for (final minute in boundaries) {
      interval = interval.gcd(minute.abs());
    }
    return interval;
  }
}
