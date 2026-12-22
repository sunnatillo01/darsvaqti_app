import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/lesson.dart';
import '../../domain/usecases/lesson_usecases.dart';

part 'lessons_state.dart';

class LessonsCubit extends Cubit<LessonsState> {
  LessonsCubit({
    required this.getLessons,
    required this.saveLesson,
    required this.deleteLesson,
    required this.deleteAll,
    required this.rescheduleAll,
    required this.requestPermission,
    required this.showTest,
    required this.getNextLesson,
  }) : super(const LessonsState());

  final GetLessons getLessons;
  final SaveLesson saveLesson;
  final DeleteLesson deleteLesson;
  final DeleteAllLessons deleteAll;
  final RescheduleAllLessons rescheduleAll;
  final RequestNotificationPermission requestPermission;
  final ShowTestNotification showTest;
  final GetNextLesson getNextLesson;

  /// Darslarni yuklaydi; ruxsat so'rash va rejalashtirish fonda davom etadi
  /// (ruxsat dialogi kutilmaydi — masalan, bildirishnomadan darsni darhol ochish uchun).
  Future<void> start() async {
    await _reload();
    unawaited(_setupReminders());
  }

  Future<void> _setupReminders() async {
    try {
      final granted = await requestPermission();
      await rescheduleAll();
      if (!granted) {
        emit(state.copyWith(
            message: 'Bildirishnomalarga ruxsat berilmagan. Sozlamalardan yoqing.'));
      }
    } catch (e) {
      emit(state.copyWith(message: 'Eslatma xatosi: $e'));
    }
  }

  Future<void> reschedule() async {
    try {
      await rescheduleAll();
      emit(state.copyWith(message: 'Eslatmalar yangilandi'));
    } catch (e) {
      emit(state.copyWith(message: 'Eslatma xatosi: $e'));
    }
  }

  Future<void> _reload({String? message}) async {
    try {
      final list = await getLessons();
      emit(state.copyWith(status: LessonsStatus.ready, lessons: list, message: message));
    } catch (_) {
      emit(state.copyWith(status: LessonsStatus.failure, message: 'Xatolik yuz berdi'));
    }
  }

  // Saqlash/o'chirishda UI darhol yangilanadi (optimistic), xato bo'lsa diskdan qayta o'qiladi.
  // Bu `Dismissible` uchun shart: o'chirilgan element shu kadrning o'zida ro'yxatdan chiqishi kerak.

  Future<void> save(Lesson lesson) async {
    final lessons = [
      for (final l in state.lessons)
        if (l.id != lesson.id) l,
      lesson,
    ]..sort(Lesson.compareBySchedule);
    emit(state.copyWith(lessons: lessons, message: 'Saqlandi'));
    try {
      await saveLesson(lesson);
    } catch (e) {
      await _reload(message: 'Eslatma xatosi: $e');
    }
  }

  Future<void> remove(int id) async {
    emit(state.copyWith(
      lessons: [for (final l in state.lessons) if (l.id != id) l],
      message: 'O\'chirildi',
    ));
    try {
      await deleteLesson(id);
    } catch (e) {
      await _reload(message: 'Xatolik: $e');
    }
  }

  /// Barcha darslarni o'chiradi (parolni unutganda profil bilan birga).
  Future<void> clearAll() async {
    await deleteAll();
    emit(state.copyWith(lessons: const []));
  }

  Future<void> toggle(Lesson lesson) => save(lesson.copyWith(enabled: !lesson.enabled));

  /// Sozlamalardagi tugma: aniq signal sozlamasini ham qayta ochadi.
  Future<bool> askPermission() => requestPermission(userInitiated: true);

  Future<void> sendTest() async {
    final ok = await requestPermission();
    if (ok) {
      await showTest();
    } else {
      emit(state.copyWith(message: 'Bildirishnomalarga ruxsat berilmagan'));
    }
  }

  NextLesson? nextLesson(DateTime now) => getNextLesson(state.lessons, now);

  Lesson? byId(int id) {
    for (final l in state.lessons) {
      if (l.id == id) return l;
    }
    return null;
  }
}
