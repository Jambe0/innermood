extension WeekRange on DateTime {
  DateTime get startOfWeek {
    final diff = weekday - DateTime.monday;
    return DateTime(year, month, day - diff);
  }

  DateTime get endOfWeek {
    return startOfWeek.add(const Duration(days: 7));
  }
}
