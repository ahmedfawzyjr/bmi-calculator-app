/// Period shown on the history screen.
enum HistoryRange {
  week(Duration(days: 7)),
  month(Duration(days: 30)),
  threeMonths(Duration(days: 90)),
  all(null);

  const HistoryRange(this.length);

  /// Null means no limit.
  final Duration? length;

  bool contains(DateTime date, {required DateTime now}) {
    final length = this.length;
    return length == null || !date.isBefore(now.subtract(length));
  }
}
