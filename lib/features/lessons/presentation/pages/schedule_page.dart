import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/uz_date.dart';
import '../cubit/lessons_cubit.dart';
import '../widgets/gradient_header_layout.dart';
import '../widgets/lesson_widgets.dart';
import 'lesson_form_page.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  DateTime _selected = _today();

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  static DateTime _shift(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LessonsCubit>();
    return BlocBuilder<LessonsCubit, LessonsState>(
      buildWhen: LessonsState.dataChanged,
      builder: (context, state) {
        final today = _today();
        // Tanlangan kun turgan hafta: bir martalik dars keyingi haftaga tushsa ham ko'rinadi.
        final monday =
            DateTime(_selected.year, _selected.month, _selected.day - (_selected.weekday - 1));
        final isThisWeek =
            !today.isBefore(monday) && today.isBefore(monday.add(const Duration(days: 7)));
        final all = List.generate(7, (i) => DateTime(monday.year, monday.month, monday.day + i));
        // Yakshanba faqat dars bo'lsa (yoki bugun bo'lsa) ko'rsatiladi.
        final days = all
            .where((d) =>
                d.weekday < 7 || sameDay(d, _selected) || state.lessons.any((l) => l.occursOn(d)))
            .toList();

        // state.lessons allaqachon kun+vaqt bo'yicha saralangan.
        final lessons = state.lessons.where((l) => l.occursOn(_selected)).toList();

        return Scaffold(
          backgroundColor: Colors.white,
          floatingActionButton: FloatingActionButton(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            onPressed: () => LessonFormPage.open(context),
            child: const Icon(Icons.add),
          ),
          body: GradientHeaderLayout(
            gradientHeight: 170,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Haftalik jadval',
                          style: TextStyle(
                              color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(monthYear(monday),
                          style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 12)),
                    ]),
                  ),
                  if (!isThisWeek)
                    TextButton(
                      onPressed: () => setState(() => _selected = today),
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      child: const Text('Bugun'),
                    ),
                  _WeekArrow(
                    icon: Icons.chevron_left_rounded,
                    tooltip: 'Oldingi hafta',
                    onTap: () => setState(() => _selected = _shift(_selected, -7)),
                  ),
                  _WeekArrow(
                    icon: Icons.chevron_right_rounded,
                    tooltip: 'Keyingi hafta',
                    onTap: () => setState(() => _selected = _shift(_selected, 7)),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppShadows.raised,
                ),
                child: Row(children: [
                  for (final d in days)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _selected = d),
                        child: _DayChip(date: d, selected: sameDay(d, _selected)),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(fullDate(_selected),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 6),
              if (state.status == LessonsStatus.loading)
                const Padding(
                    padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
              else if (lessons.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Text('Bu kunda dars yo\'q',
                      style: TextStyle(color: AppColors.text, fontSize: 13)),
                ),
              for (final l in lessons)
                Dismissible(
                  key: ValueKey('sch_${l.id}_${_selected.millisecondsSinceEpoch}'),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (_) => confirmDeleteLesson(context),
                  onDismissed: (_) => cubit.remove(l.id),
                  background: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    decoration: BoxDecoration(
                        color: Colors.redAccent, borderRadius: BorderRadius.circular(14)),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child:
                      ScheduleLessonCard(lesson: l, onTap: () => LessonFormPage.open(context, l)),
                ),
              const SizedBox(height: 70), // FAB uchun joy
            ],
          ),
        );
      },
    );
  }
}

class _WeekArrow extends StatelessWidget {
  const _WeekArrow({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.white, size: 28),
        visualDensity: VisualDensity.compact,
      );
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.date, required this.selected});
  final DateTime date;
  final bool selected;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          Text(weekdayShort(date.weekday),
              style: TextStyle(fontSize: 11, color: selected ? Colors.white70 : AppColors.text)),
          const SizedBox(height: 4),
          Text('${date.day}',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.dark)),
        ]),
      );
}
