import '../../domain/entities/lesson.dart';
import '../../domain/repositories/lesson_repository.dart';
import '../datasources/lesson_local_data_source.dart';
import '../models/lesson_model.dart';

class LessonRepositoryImpl implements LessonRepository {
  LessonRepositoryImpl(this._ds);
  final LessonLocalDataSource _ds;

  /// Xotiradagi nusxa: JSON faqat bir marta o'qiladi va decode qilinadi.
  List<Lesson>? _cache;

  Future<List<Lesson>> _all() async =>
      _cache ??= (await _ds.read()).map(LessonModel.fromJson).toList();

  Future<void> _write(List<Lesson> all) async {
    await _ds.write(all.map(LessonModel.toJson).toList());
    _cache = all; // faqat muvaffaqiyatli yozilgandan keyin
  }

  @override
  Future<List<Lesson>> getAll() async => List.of(await _all());

  @override
  Future<void> save(Lesson lesson) async {
    final all = List.of(await _all());
    final i = all.indexWhere((e) => e.id == lesson.id);
    i >= 0 ? all[i] = lesson : all.add(lesson);
    await _write(all);
  }

  @override
  Future<void> delete(int id) async {
    await _write([for (final e in await _all()) if (e.id != id) e]);
  }

  @override
  Future<void> clear() => _write([]);
}
