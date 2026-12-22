import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/lessons_cubit.dart';
import '../widgets/gradient_header_layout.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  /// Versiya pubspec.yaml dan olinadi (qo'lda yozilmaydi).
  static final Future<String> _version =
      PackageInfo.fromPlatform().then((i) => i.version, onError: (_) => '');

  @override
  Widget build(BuildContext context) {
    final lessons = context.read<LessonsCubit>();
    final auth = context.read<AuthCubit>();
    final name = context.select((AuthCubit c) => c.state.name);
    final count = context.select((LessonsCubit c) => c.state.lessons.length);

    return Scaffold(
      backgroundColor: Colors.white,
      body: GradientHeaderLayout(
        gradientHeight: 150,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Sozlamalar',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 20),
          _ProfileCard(name: name, lessonCount: count),
          const _SectionTitle('Bildirishnomalar'),
          _Group(children: [
            _Tile(
              icon: Icons.notifications_outlined,
              title: 'Bildirishnomaga ruxsat',
              subtitle: 'Ruxsat so\'rash / holatni tekshirish',
              onTap: () async {
                final ok = await lessons.askPermission();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(ok
                          ? 'Ruxsat berilgan ✅'
                          : 'Ruxsat berilmagan. Telefon sozlamalaridan yoqing.')));
                }
              },
            ),
            _Tile(
              icon: Icons.send_outlined,
              title: 'Test bildirishnoma',
              subtitle: 'Hoziroq namunani yuborish',
              onTap: lessons.sendTest,
            ),
            _Tile(
              icon: Icons.sync,
              title: 'Eslatmalarni yangilash',
              subtitle: 'Barcha eslatmalarni qayta rejalashtirish',
              onTap: lessons.reschedule,
            ),
          ]),
          const _SectionTitle('Xavfsizlik'),
          _Group(children: [
            _Tile(
              icon: Icons.lock_outline_rounded,
              title: 'Ilovani qulflash',
              subtitle: 'Hozir parol so\'rash ekraniga o\'tish',
              onTap: auth.lock,
            ),
            _Tile(
              icon: Icons.manage_accounts_outlined,
              title: 'Ism va parolni o\'zgartirish',
              subtitle: 'Profilni qayta o\'rnatish (darslar saqlanadi)',
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Profilni qayta o\'rnatasizmi?'),
                    content: const Text(
                        'Ism va parol o\'chiriladi, so\'ng yangisini kiritasiz. Darslar saqlanib qoladi.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c, false), child: const Text('Yo\'q')),
                      TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Ha')),
                    ],
                  ),
                );
                if (ok == true) await auth.reset();
              },
            ),
          ]),
          const _SectionTitle('Ilova'),
          _Group(children: [
            FutureBuilder(
              future: _version,
              builder: (_, v) => _Tile(
                icon: Icons.info_outline,
                title: 'Ilova haqida',
                subtitle: 'DarsVaqti ${v.data ?? ''}',
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'DarsVaqti',
                  applicationVersion: v.data,
                  children: const [Text('Ustozlar uchun dars jadvali va eslatma ilovasi.')],
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.name, required this.lessonCount});
  final String name;
  final int lessonCount;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppShadows.raised,
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.primary,
            child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                style: const TextStyle(
                    color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('Ustoz • $lessonCount ta dars',
                  style: const TextStyle(fontSize: 12, color: AppColors.text)),
            ]),
          ),
          const Icon(Icons.verified_user_outlined, color: AppColors.primary),
        ]),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 8),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text, letterSpacing: .8)),
      );
}

/// Bir nechta qatorni chegarali kartaga jamlaydi, orasiga chiziq qo'yadi.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  // Material: ListTile bosilganda to'lqin (ripple) oq fon ustida ko'rinsin.
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: AppColors.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(height: 1, indent: 68, color: AppColors.border),
              children[i],
            ],
          ]),
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0x142563EB),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.text)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.text, size: 20),
        onTap: onTap,
      );
}
