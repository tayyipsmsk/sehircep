// P-9.4 – Arıza Bildir ekranı

import 'package:flutter/material.dart';

/// Kategori simgesi. Kimlikler `report_categories` belgeleriyle aynıdır;
/// sonradan eklenen kategoriler genel simgeyle görünür.
IconData reportCategoryIcon(String categoryId) => switch (categoryId) {
  'yol-kaldirim' => Icons.construction_outlined,
  'aydinlatma' => Icons.lightbulb_outline_rounded,
  'cop-temizlik' => Icons.delete_outline_rounded,
  'su-kanal' => Icons.water_drop_outlined,
  'park-bahce' => Icons.park_outlined,
  'sokak-hayvani' => Icons.pets_outlined,
  _ => Icons.report_problem_outlined,
};
