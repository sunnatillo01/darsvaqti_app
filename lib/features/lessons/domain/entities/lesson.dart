import 'package:equatable/equatable.dart';

import '../../../../core/utils/uz_date.dart';

class Lesson extends Equatable {
  const Lesson({
    required this.id,
    required this.subject,
    required this.className,
    required this.weekday,
    required this.hour,
    required this.minute,
    this.room = '',
    this.durationMinutes = 45,
    this.remindBefore = 15,
    this.repeatWeekly = true,
    this.onceDate,
    this.enabled = true,
  });

  final int id;
  final String subject;
  final String className; // masalan "9-A sinf"
  final int weekday; // 1..7
  final int hour;
  final int minute;
  final String room;
  final int durationMinutes;
  final int remindBefore; // daqiqa
  final bool repeatWeekly;
  final DateTime? onceDate; // repeatWeekly=false bo'lsa — dars sanasi
  final bool enabled; // eslatma yoqilganmi

  int get minutesOfDay => hour * 60 + minute;
  String get timeLabel => hm(minutesOfDay);
  String get endLabel => hm(minutesOfDay + durationMinutes);

  String get placeLabel => room.isEmpty ? className : '$className · $room';

  /// Jadval tartibi: avval kun, keyin vaqt.
  static int compareBySchedule(Lesson a, Lesson b) => a.weekday != b.weekday
      ? a.weekday.compareTo(b.weekday)
      : a.minutesOfDay.compareTo(b.minutesOfDay);

  DateTime startOn(DateTime day) => DateTime(day.year, day.month, day.day, hour, minute);

  /// Dars shu kunda bo'ladimi?
  bool occursOn(DateTime day) {
    if (repeatWeekly) return day.weekday == weekday;
    final d = onceDate;
    return d != null && d.year == day.year && d.month == day.month && d.day == day.day;
  }

  /// Keyingi boshlanish vaqti (yo'q bo'lsa null).
  DateTime? nextStart(DateTime now) {
    if (repeatWeekly) return _nextWeekly(weekday, hour, minute, now);
    final d = onceDate;
    if (d == null) return null;
    final s = startOn(d);
    return s.isAfter(now) ? s : null;
  }

  /// Bir martalik dars uchun eng yaqin sana.
  static DateTime firstOccurrenceDate(int weekday, int hour, int minute, DateTime now) {
    final s = _nextWeekly(weekday, hour, minute, now);
    return DateTime(s.year, s.month, s.day);
  }

  /// `now` dan keyingi birinchi `weekday` kuni soat `hour:minute` (sikl'siz, O(1)).
  static DateTime _nextWeekly(int weekday, int hour, int minute, DateTime now) {
    final s = DateTime(now.year, now.month, now.day + (weekday - now.weekday) % 7, hour, minute);
    return s.isAfter(now) ? s : DateTime(s.year, s.month, s.day + 7, hour, minute);
  }

  Lesson copyWith({
    String? subject,
    String? className,
    int? weekday,
    int? hour,
    int? minute,
    String? room,
    int? durationMinutes,
    int? remindBefore,
    bool? repeatWeekly,
    DateTime? onceDate,
    bool clearOnceDate = false,
    bool? enabled,
  }) =>
      Lesson(
        id: id,
        subject: subject ?? this.subject,
        className: className ?? this.className,
        weekday: weekday ?? this.weekday,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        room: room ?? this.room,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        remindBefore: remindBefore ?? this.remindBefore,
        repeatWeekly: repeatWeekly ?? this.repeatWeekly,
        onceDate: clearOnceDate ? null : (onceDate ?? this.onceDate),
        enabled: enabled ?? this.enabled,
      );

  @override
  List<Object?> get props => [
        id, subject, className, weekday, hour, minute, room,
        durationMinutes, remindBefore, repeatWeekly, onceDate, enabled,
      ];
}

class NextLesson {
  const NextLesson(this.lesson, this.start);
  final Lesson lesson;
  final DateTime start;
}
