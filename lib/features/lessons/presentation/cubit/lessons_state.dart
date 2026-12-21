part of 'lessons_cubit.dart';

enum LessonsStatus { loading, ready, failure }

class LessonsState extends Equatable {
  const LessonsState({
    this.status = LessonsStatus.loading,
    this.lessons = const [],
    this.message,
  });

  final LessonsStatus status;
  final List<Lesson> lessons;
  final String? message; // snackbar uchun xabar

  LessonsState copyWith({LessonsStatus? status, List<Lesson>? lessons, String? message}) =>
      LessonsState(
        status: status ?? this.status,
        lessons: lessons ?? this.lessons,
        message: message,
      );

  /// Faqat `message` o'zgargan bo'lsa, sahifalarni qayta chizish shart emas.
  static bool dataChanged(LessonsState p, LessonsState c) =>
      p.status != c.status || p.lessons != c.lessons;

  @override
  List<Object?> get props => [status, lessons, message];
}
