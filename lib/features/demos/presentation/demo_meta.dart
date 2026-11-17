import 'dart:convert';

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Kind tags for demo cards.
const List<String> kDemoKinds = ['full', 'rough', 'idea', 'live', 'chart', 'other'];

String kindLabel(String kind) {
  switch (kind) {
    case 'full':
      return 'Full song';
    case 'rough':
      return 'Rough';
    case 'idea':
      return 'Idea';
    case 'live':
      return 'Live';
    case 'chart':
      return 'Chart';
    default:
      return 'Other';
  }
}

Color kindColor(String kind) {
  switch (kind) {
    case 'full':
      return AppColors.success;
    case 'rough':
      return AppColors.primary;
    case 'idea':
      return AppColors.accent;
    case 'live':
      return AppColors.info;
    case 'chart':
      return AppColors.secondary;
    default:
      return AppColors.textMuted;
  }
}

IconData kindIcon(String kind) {
  switch (kind) {
    case 'full':
      return Icons.album_outlined;
    case 'rough':
      return Icons.audio_file_outlined;
    case 'idea':
      return Icons.lightbulb_outline;
    case 'live':
      return Icons.mic_external_on_outlined;
    case 'chart':
      return Icons.description_outlined;
    default:
      return Icons.music_note_outlined;
  }
}

/// Authors are stored as a JSON array of member names.
List<String> decodeAuthors(String json) {
  try {
    final decoded = jsonDecode(json);
    if (decoded is List) {
      return decoded.whereType<String>().toList();
    }
  } catch (_) {}
  return [];
}
