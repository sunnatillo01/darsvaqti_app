import 'package:flutter/painting.dart';

/// Figma dizayndagi ranglar.
class AppColors {
  static const primary = Color(0xFF2563EB); // asosiy
  static const reminder = Color(0xFFFBBF24); // eslatma
  static const dark = Color(0xFF0F172A); // sarlavha
  static const text = Color(0xFF64748B); // matn
  static const background = Color(0xFFF3F4F6); // fon
  static const border = Color(0xFFE5E7EB);
  static const reminderSoft = Color(0x2EFBBF24); // eslatma ~18%
  static const gradientTop = Color(0xFF0F172A);
  static const gradientBottom = Color(0xFF1E40AF);
}

class AppShadows {
  /// Gradient ustida "suzib" turadigan katta kartalar.
  static const raised = [
    BoxShadow(color: Color(0x1F0F172A), blurRadius: 24, offset: Offset(0, 10)),
  ];

  /// Ro'yxatdagi oddiy kartalar.
  static const card = [
    BoxShadow(color: Color(0x0F0F172A), blurRadius: 10, offset: Offset(0, 3)),
  ];
}
