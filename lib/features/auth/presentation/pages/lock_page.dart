import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../lessons/presentation/cubit/lessons_cubit.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_widgets.dart';

/// Keyingi kirishlar: faqat parol so'raladi.
class LockPage extends StatefulWidget {
  const LockPage({super.key});

  @override
  State<LockPage> createState() => _LockPageState();
}

class _LockPageState extends State<LockPage> with SingleTickerProviderStateMixin {
  final _password = TextEditingController();
  late final _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _submit() {
    // To'g'ri bo'lsa, app.dart dagi listener asosiy sahifaga o'tkazadi.
    if (context.read<AuthCubit>().unlock(_password.text)) return;
    HapticFeedback.mediumImpact();
    _password.clear();
    setState(() => _error = 'Parol noto\'g\'ri');
    _shake.forward(from: 0);
  }

  Future<void> _forgot() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Parolni unutdingizmi?'),
        content: const Text(
            'Xavfsizlik uchun ism, parol va barcha darslar o\'chiriladi. '
            'So\'ng ilovani boshidan sozlaysiz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Bekor qilish')),
          TextButton(onPressed: () => Navigator.pop(c, true), style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
              child: const Text('Hammasini o\'chirish')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    // Darslar ham o'chiriladi: aks holda qulfni shu tugma orqali chetlab o'tish mumkin edi.
    final auth = context.read<AuthCubit>();
    await context.read<LessonsCubit>().clearAll();
    await auth.reset();
  }

  @override
  Widget build(BuildContext context) {
    final name = context.select((AuthCubit c) => c.state.name);
    return AuthScaffold(
      header: CircleAvatar(
        radius: 38,
        backgroundColor: const Color(0x1FFFFFFF),
        child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
      ),
      title: 'Salom, $name!',
      subtitle: 'Davom etish uchun parolni kiriting',
      child: AnimatedBuilder(
        animation: _shake,
        builder: (_, child) => Transform.translate(
          offset: Offset(sin(_shake.value * pi * 4) * 10 * (1 - _shake.value), 0),
          child: child,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const FieldLabel('Parol'),
          PasswordField(
            controller: _password,
            autofocus: true,
            errorText: _error,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _submit, child: const Text('Kirish')),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _forgot,
            style: TextButton.styleFrom(foregroundColor: AppColors.text),
            child: const Text('Parolni unutdingizmi?', style: TextStyle(fontSize: 13)),
          ),
        ]),
      ),
    );
  }
}
