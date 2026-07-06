import '../core/constants/app_constants.dart';

class PairSettings {
  const PairSettings({
    required this.promptText,
    required this.promptMinutes,
    required this.quickReplies,
  });

  final String promptText;
  final int promptMinutes;
  final List<String> quickReplies;

  factory PairSettings.defaults() {
    return const PairSettings(
      promptText: AppConstants.defaultPrompt,
      promptMinutes: 60,
      quickReplies: AppConstants.defaultQuickReplies,
    );
  }

  factory PairSettings.fromMap(Map<String, dynamic>? map) {
    final fallback = PairSettings.defaults();
    if (map == null) {
      return fallback;
    }

    final replies =
        (map['quickReplies'] as List<dynamic>?)
            ?.whereType<String>()
            .where((value) => value.trim().isNotEmpty)
            .take(5)
            .toList() ??
        fallback.quickReplies;

    return PairSettings(
      promptText: (map['promptText'] as String?)?.trim().isNotEmpty == true
          ? (map['promptText'] as String)
          : fallback.promptText,
      promptMinutes:
          (map['promptMinutes'] as num?)?.toInt() ?? fallback.promptMinutes,
      quickReplies: replies.isEmpty ? fallback.quickReplies : replies,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'promptText': promptText,
      'promptMinutes': promptMinutes,
      'quickReplies': quickReplies,
    };
  }
}
