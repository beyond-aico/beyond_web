import 'package:flutter/material.dart';

/// يرجّع رقم يناسب عرض الشاشة.
/// xs: للموبايل، md: للتابلت، xl: للديسكتوب.
double sizeByWidth(BuildContext context, {
  required double xs,
  required double md,
  required double xl,
}) {
  final w = MediaQuery.of(context).size.width;
  if (w < 600) return xs;      // موبايل
  if (w < 1100) return md;     // تابلت / لابتوب صغير
  return xl;                   // شاشات كبيرة
}
