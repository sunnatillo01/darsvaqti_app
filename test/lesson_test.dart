import 'package:flutter_test/flutter_test.dart';

import 'package:darsvaqti_app/core/utils/uz_date.dart';
import 'package:darsvaqti_app/features/lessons/data/datasources/lesson_local_data_source.dart';
import 'package:darsvaqti_app/features/lessons/data/repositories/lesson_repository_impl.dart';
import 'package:darsvaqti_app/features/lessons/domain/entities/lesson.dart';
import 'package:darsvaqti_app/features/lessons/domain/services/lesson_reminder_scheduler.dart';
import 'package:darsvaqti_app/features/lessons/domain/usecases/lesson_usecases.dart';
import 'package:darsvaqti_app/features/lessons/presentation/cubit/lessons_cubit.dart';

class _FakeDataSource implements LessonLocalDataSource {
  List<Map<String, dynamic>> items = [];
  int reads = 0;

  @override
  Future<List<Map<String, dynamic>>> read() async {
    reads++;
    return List.of(items);
  }

  @override
  Future<void> write(List<Map<String, dynamic>> items) async => this.items = items;
}

class _FakeScheduler implements LessonReminderScheduler {
  final cancelled = <int>[];

  @override
  Future<bool> requestPermission({bool userInitiated = false}) async => true;
  @override
  Future<void> schedule(Lesson lesson) async {}
  @override
  Future<void> cancel(int lessonId) async => cancelled.add(lessonId);
  List<Lesson>? rescheduledWith;
  @override
  Future<void> rescheduleAll(List<Lesson> lessons) async => rescheduledWith = lessons;
  @override
  Future<void> showTest() async {}
}

Lesson _lesson({
  int id = 1,
  int weekday = DateTime.monday,
  int hour = 9,
  int minute = 0,
  bool repeat = true,
  DateTime? once,
}) =>
    Lesson(
      id: id,
      subject: 'Matematika',
      className: '9-A sinf',
      weekday: weekday,
      hour: hour,
      minute: minute,
      repeatWeekly: repeat,
      onceDate: once,
    );

void main() {
  // 2026-yil 5-oktabr — dushanba
  final mondayMorning = DateTime(2026, 10, 5, 8, 31);

  group('Lesson', () {
    test('tugash vaqti davomiylikdan hisoblanadi', () {
      expect(_lesson().endLabel, '09:45');
    });

    test('haftalik dars bugun hali boshlanmagan bo\'lsa — bugun', () {
      expect(_lesson().nextStart(mondayMorning), DateTime(2026, 10, 5, 9, 0));
    });

    test('haftalik dars boshlanib bo\'lgan bo\'lsa — keyingi hafta', () {
      final now = DateTime(2026, 10, 5, 9, 30);
      expect(_lesson().nextStart(now), DateTime(2026, 10, 12, 9, 0));
    });

    test('bir martalik dars o\'tib ketgan bo\'lsa — null', () {
      final l = _lesson(repeat: false, once: DateTime(2026, 10, 1));
      expect(l.nextStart(mondayMorning), isNull);
    });

    test('firstOccurrenceDate keyingi mos kunni topadi', () {
      final now = DateTime(2026, 10, 5, 10, 0); // dars vaqti o'tgan
      expect(Lesson.firstOccurrenceDate(DateTime.monday, 9, 0, now), DateTime(2026, 10, 12));
    });
  });

  group('Lesson.nextStart (hafta o\'tishi)', () {
    test('shanbadan yakshanbaga', () {
      final sat = DateTime(2026, 10, 10, 12, 0); // shanba
      expect(_lesson(weekday: DateTime.sunday).nextStart(sat), DateTime(2026, 10, 11, 9, 0));
    });

    test('yakshanbadan dushanbaga, oy chegarasidan o\'tib', () {
      final sun = DateTime(2026, 11, 1, 20, 0); // yakshanba
      expect(_lesson().nextStart(sun), DateTime(2026, 11, 2, 9, 0));
    });

    test('aynan dars vaqtida — keyingi hafta', () {
      final now = DateTime(2026, 10, 5, 9, 0);
      expect(_lesson().nextStart(now), DateTime(2026, 10, 12, 9, 0));
    });

    test('compareBySchedule kun, keyin vaqt bo\'yicha saralaydi', () {
      final list = [
        _lesson(id: 1, weekday: 2, hour: 8),
        _lesson(id: 2, weekday: 1, hour: 13),
        _lesson(id: 3, weekday: 1, hour: 9),
      ]..sort(Lesson.compareBySchedule);
      expect(list.map((e) => e.id), [3, 2, 1]);
    });
  });

  group('LessonRepositoryImpl', () {
    test('JSON faqat bir marta o\'qiladi, yozuvlar keshda ko\'rinadi', () async {
      final ds = _FakeDataSource();
      final repo = LessonRepositoryImpl(ds);
      await repo.save(_lesson(id: 1));
      await repo.save(_lesson(id: 2));
      await repo.save(_lesson(id: 1, hour: 10));
      await repo.delete(2);
      final all = await repo.getAll();
      expect(all.map((e) => (e.id, e.hour)), [(1, 10)]);
      expect(ds.reads, 1);
      expect(ds.items.length, 1);
    });

    test('bir vaqtda saqlashlar bir-birini o\'chirmaydi', () async {
      final ds = _FakeDataSource();
      final repo = LessonRepositoryImpl(ds);
      await Future.wait([for (var i = 1; i <= 5; i++) repo.save(_lesson(id: i))]);
      expect((await repo.getAll()).map((e) => e.id), [1, 2, 3, 4, 5]);
      expect(ds.items, hasLength(5));
    });

    test('getAll nusxa qaytaradi — keshni buzib bo\'lmaydi', () async {
      final repo = LessonRepositoryImpl(_FakeDataSource());
      await repo.save(_lesson(id: 1));
      (await repo.getAll()).clear();
      expect(await repo.getAll(), hasLength(1));
    });
  });

  group('DeleteAllLessons', () {
    test('darslarni o\'chiradi va eslatmalarni bekor qiladi', () async {
      final repo = LessonRepositoryImpl(_FakeDataSource());
      final scheduler = _FakeScheduler();
      await repo.save(_lesson(id: 1));
      await repo.save(_lesson(id: 2));
      await DeleteAllLessons(repo, scheduler)();
      expect(await repo.getAll(), isEmpty);
      expect(scheduler.rescheduledWith, isEmpty);
    });
  });

  group('LessonsCubit', () {
    test('remove darsni darhol state\'dan olib tashlaydi (Dismissible uchun)', () async {
      final repo = LessonRepositoryImpl(_FakeDataSource());
      final scheduler = _FakeScheduler();
      final cubit = LessonsCubit(
        getLessons: GetLessons(repo),
        saveLesson: SaveLesson(repo, scheduler),
        deleteLesson: DeleteLesson(repo, scheduler),
        deleteAll: DeleteAllLessons(repo, scheduler),
        rescheduleAll: RescheduleAllLessons(repo, scheduler),
        requestPermission: RequestNotificationPermission(scheduler),
        showTest: ShowTestNotification(scheduler),
        getNextLesson: GetNextLesson(),
      );
      await cubit.save(_lesson(id: 1, hour: 13));
      await cubit.save(_lesson(id: 2, hour: 9));
      expect(cubit.state.lessons.map((e) => e.id), [2, 1]); // saralangan

      final pending = cubit.remove(2);
      expect(cubit.state.lessons.map((e) => e.id), [1]); // await'dan oldin
      await pending;
      expect((await repo.getAll()).map((e) => e.id), [1]);
      expect(scheduler.cancelled, [2]);
      await cubit.close();
    });
  });

  group('GetNextLesson', () {
    test('eng yaqin darsni tanlaydi', () {
      final lessons = [_lesson(id: 1, hour: 13), _lesson(id: 2, hour: 9)];
      final next = GetNextLesson()(lessons, mondayMorning);
      expect(next?.lesson.id, 2);
    });

    test('darslar bo\'lmasa — null', () {
      expect(GetNextLesson()([], mondayMorning), isNull);
    });
  });

  group('uz_date', () {
    test('29 daqiqadan keyin', () {
      expect(untilLabel(DateTime(2026, 10, 5, 9, 0), mondayMorning),
          '29 daqiqadan keyin boshlanadi');
    });

    test('sana formati', () {
      expect(fullDate(DateTime(2026, 10, 5)), 'Dushanba, 5-oktabr');
      expect(monthYear(DateTime(2026, 10, 5)), 'Oktabr, 2026');
    });
  });
}