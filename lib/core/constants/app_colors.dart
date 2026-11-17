import 'package:flutter/material.dart';

class AppColors {
  // Deep Basalt & Warm Sandstone foundation (Organic Earthy Dark)
  static const Color background = Color(0xFF131211);
  static const Color surface = Color(0xFF1D1B19);
  static const Color surfaceLight = Color(0xFF282522);
  static const Color card = Color(0xFF1D1B19);
  static const Color border = Color(0xFF3D3833);

  // Core Brand & Accent Hierarchy (Earthy Natural WA Rock Palette)
  static const Color primary = Color(0xFFD2693E); // Earthy Terracotta / Red Bushranger Earth
  static const Color primaryLight = Color(0xFFE08259);
  static const Color primaryDark = Color(0xFFB8532A);

  static const Color secondary = Color(0xFF5E9E82); // Dusty Eucalyptus / Sage
  static const Color accent = Color(0xFFDE9F3F); // Warm Desert Ochre / Vintage Tungsten

  // Distinct Semantic Colors (Natural & Muted)
  static const Color success = Color(0xFF4F9A68); // Forest Moss / Olive (Paid, Done, Success)
  static const Color warning = Color(0xFFDE7A33); // Sunset Copper (Alerts, Load-in)
  static const Color error = Color(0xFFCE4A4A); // Burnt Brick / Deep Clay (Delete, Overdue, Expense)
  static const Color info = Color(0xFF5B8E8B); // Dusty River Stone (Info, Links)

  // Typography Hierarchy (Warm Parchment & Weathered Bone)
  static const Color textPrimary = Color(0xFFF5EFEB);
  static const Color textSecondary = Color(0xFFB5ADA3);
  // Muted text keeps >= 4.5:1 contrast on surface for small captions.
  static const Color textMuted = Color(0xFF8D8579);

  // Badges & Tag Highlights
  static const Color originalBadge = Color(0xFFD2693E); // Terracotta for Moondyne Originals
  static const Color coverBadge = Color(0xFF5E9E82); // Dusty Eucalyptus for Covers
  static const Color gigBadge = Color(0xFFDE9F3F); // Desert Ochre for Live Shows
  static const Color incomeColor = Color(0xFF4F9A68); // Forest Moss
  static const Color expenseColor = Color(0xFFCE4A4A); // Burnt Brick
  static const Color invoiceColor = Color(0xFFDE7A33); // Sunset Copper

  // Band Member Signature Colors (Earthy & Natural)
  static const Color memberToby = Color(0xFFD2693E); // Terracotta (Guitar)
  static const Color memberZeke = Color(0xFF5E9E82); // Dusty Eucalyptus (Guitar)
  static const Color memberTaya = Color(0xFFDE9F3F); // Desert Ochre (Vocals)
  static const Color memberEwen = Color(0xFFDE7A33); // Sunset Copper (Drums)
  static const Color memberRhys = Color(0xFF4F9A68); // Forest Olive (Bass)
}
