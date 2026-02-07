/// Date calculation utility for computing time differences
/// Handles leap years, month lengths, and provides accurate calculations
class DateCalculator {
  /// Calculate the difference between two dates
  /// Returns a map with years, months, weeks, and days
  static Map<String, int> calculateDifference(DateTime from, DateTime to) {
    // Ensure 'from' is before 'to'
    DateTime start = from.isBefore(to) ? from : to;
    DateTime end = from.isBefore(to) ? to : from;

    int years = 0;
    int months = 0;
    int days = 0;

    // Calculate years
    years = end.year - start.year;
    
    // Adjust if we haven't reached the anniversary yet
    DateTime tempDate = DateTime(start.year + years, start.month, start.day);
    if (tempDate.isAfter(end)) {
      years--;
      tempDate = DateTime(start.year + years, start.month, start.day);
    }

    // Calculate months
    int monthDiff = (end.year - tempDate.year) * 12 + end.month - tempDate.month;
    DateTime monthCheck = _addMonths(tempDate, monthDiff);
    
    if (monthCheck.isAfter(end)) {
      monthDiff--;
    }
    months = monthDiff;

    // Calculate remaining days
    DateTime afterMonths = _addMonths(tempDate, months);
    days = end.difference(afterMonths).inDays;

    return {
      'years': years,
      'months': months,
      'days': days,
    };
  }

  /// Add months to a date, handling edge cases
  static DateTime _addMonths(DateTime date, int months) {
    int year = date.year + (date.month + months - 1) ~/ 12;
    int month = (date.month + months - 1) % 12 + 1;
    int day = date.day;
    
    // Handle days that don't exist in target month
    int maxDay = DateTime(year, month + 1, 0).day;
    if (day > maxDay) {
      day = maxDay;
    }
    
    return DateTime(year, month, day);
  }

  /// Calculate total days between two dates
  static int totalDays(DateTime from, DateTime to) {
    return to.difference(from).inDays.abs();
  }

  /// Calculate total weeks between two dates
  static int totalWeeks(DateTime from, DateTime to) {
    return (totalDays(from, to) / 7).floor();
  }

  /// Format the time difference based on enabled units
  static String formatDifference({
    required DateTime eventDate,
    required bool showYears,
    required bool showMonths,
    required bool showWeeks,
    required bool showDays,
  }) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime target = DateTime(eventDate.year, eventDate.month, eventDate.day);
    
    // Calculate the difference
    Map<String, int> diff = calculateDifference(today, target);
    
    List<String> parts = [];
    int remainingDays = totalDays(today, target);
    
    if (showYears && diff['years']! > 0) {
      parts.add('${diff['years']}');
    }
    
    if (showMonths) {
      int months = diff['months']!;
      if (!showYears) {
        // Convert years to months if not showing years
        months += diff['years']! * 12;
      }
      if (months > 0) {
        parts.add('$months');
      }
    }
    
    int daysRemaining = diff['days']!;
    
    if (showWeeks) {
      int weeks = daysRemaining ~/ 7;
      if (!showMonths && !showYears) {
        // If not showing months or years, calculate from total
        weeks = totalWeeks(today, target);
        daysRemaining = remainingDays % 7;
      } else {
        daysRemaining = daysRemaining % 7;
      }
      if (weeks > 0) {
        parts.add('$weeks');
      }
    }
    
    if (showDays) {
      if (!showWeeks && !showMonths && !showYears) {
        parts.add('$remainingDays');
      } else if (daysRemaining > 0 || parts.isEmpty) {
        parts.add('$daysRemaining');
      }
    }
    
    return parts.isEmpty ? '0' : parts.join('/');
  }

  /// Get the unit labels based on enabled units
  static String getUnitLabels({
    required bool showYears,
    required bool showMonths,
    required bool showWeeks,
    required bool showDays,
    required DateTime eventDate,
  }) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime target = DateTime(eventDate.year, eventDate.month, eventDate.day);
    
    Map<String, int> diff = calculateDifference(today, target);
    
    List<String> labels = [];
    
    if (!showYears && !showMonths && !showWeeks && !showDays) {
      return 'days';
    }
    
    if (showYears && diff['years']! > 0) {
      labels.add(diff['years'] == 1 ? 'year' : 'years');
    }
    
    if (showMonths) {
      int months = diff['months']!;
      if (!showYears) {
        months += diff['years']! * 12;
      }
      if (months > 0) {
        labels.add(months == 1 ? 'month' : 'months');
      }
    }
    
    int daysRemaining = diff['days']!;
    int remainingDays = totalDays(today, target);
    
    if (showWeeks) {
      int weeks = daysRemaining ~/ 7;
      if (!showMonths && !showYears) {
        weeks = totalWeeks(today, target);
        daysRemaining = remainingDays % 7;
      } else {
        daysRemaining = daysRemaining % 7;
      }
      if (weeks > 0) {
        labels.add(weeks == 1 ? 'week' : 'weeks');
      }
    }
    
    if (showDays) {
      if (!showWeeks && !showMonths && !showYears) {
        labels.add(remainingDays == 1 ? 'day' : 'days');
      } else if (daysRemaining > 0 || labels.isEmpty) {
        labels.add(daysRemaining == 1 ? 'day' : 'days');
      }
    }
    
    return labels.isEmpty ? 'days' : labels.join('/');
  }
}
