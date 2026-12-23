import 'package:flutter/foundation.dart';

import 'emotion_type.dart';

/// Offline-first voice venting entry stored privately on-device.
@immutable
class VentEntry {
  const VentEntry({
    required this.id,
    required this.createdAt,
    required this.durationMs,
    required this.transcript,
    required this.dominantEmotion,
    required this.emotionScores,
    required this.reflection,
    this.audioPath,
    this.isLocked = false,
    this.updatedAt,
  });

  final String id;
  final DateTime createdAt;
  final int durationMs;
  final String transcript;
  final String? audioPath;
  final EmotionType dominantEmotion;
  final Map<EmotionType, double> emotionScores;
  final String reflection;
  final bool isLocked;
  final DateTime? updatedAt;

  int get wordCount {
    final trimmed = transcript.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  String get formattedDuration {
    final totalSeconds = (durationMs / 1000).round().clamp(0, 86400);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String get previewText {
    final collapsed = transcript.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (collapsed.length <= 140) return collapsed;
    return '${collapsed.substring(0, 140).trimRight()}...';
  }

  List<MapEntry<EmotionType, double>> get sortedScores {
    final list = emotionScores.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  VentEntry copyWith({
    String? id,
    DateTime? createdAt,
    int? durationMs,
    String? transcript,
    String? audioPath,
    bool clearAudioPath = false,
    EmotionType? dominantEmotion,
    Map<EmotionType, double>? emotionScores,
    String? reflection,
    bool? isLocked,
    DateTime? updatedAt,
  }) {
    return VentEntry(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      durationMs: durationMs ?? this.durationMs,
      transcript: transcript ?? this.transcript,
      audioPath: clearAudioPath ? null : (audioPath ?? this.audioPath),
      dominantEmotion: dominantEmotion ?? this.dominantEmotion,
      emotionScores: emotionScores ?? this.emotionScores,
      reflection: reflection ?? this.reflection,
      isLocked: isLocked ?? this.isLocked,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'durationMs': durationMs,
      'transcript': transcript,
      'audioPath': audioPath,
      'dominantEmotion': dominantEmotion.name,
      'emotionScores': {
        for (final entry in emotionScores.entries) entry.key.name: entry.value,
      },
      'reflection': reflection,
      'isLocked': isLocked,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory VentEntry.fromJson(Map<String, dynamic> json) {
    final rawScores = json['emotionScores'];
    final scores = <EmotionType, double>{};
    if (rawScores is Map) {
      rawScores.forEach((key, value) {
        if (value is num) {
          scores[EmotionType.fromName(key.toString())] =
              value.toDouble().clamp(0.0, 1.0);
        }
      });
    }

    final dominant = EmotionType.fromName(json['dominantEmotion'] as String?);
    if (scores.isEmpty) {
      scores[dominant] = 1.0;
    }

    return VentEntry(
      id: (json['id'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      transcript: (json['transcript'] as String?) ?? '',
      audioPath: json['audioPath'] as String?,
      dominantEmotion: dominant,
      emotionScores: scores,
      reflection: (json['reflection'] as String?) ?? '',
      isLocked: (json['isLocked'] as bool?) ?? false,
      updatedAt: json['updatedAt'] is String
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VentEntry &&
        other.id == id &&
        other.createdAt == createdAt &&
        other.durationMs == durationMs &&
        other.transcript == transcript &&
        other.audioPath == audioPath &&
        other.dominantEmotion == dominantEmotion &&
        mapEquals(other.emotionScores, emotionScores) &&
        other.reflection == reflection &&
        other.isLocked == isLocked &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        createdAt,
        durationMs,
        transcript,
        audioPath,
        dominantEmotion,
        reflection,
        isLocked,
        updatedAt,
      );
}
