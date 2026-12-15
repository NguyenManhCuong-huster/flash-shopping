import 'package:flutter/material.dart';
import '../../core/model_common.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';

class AiConversation {
  const AiConversation({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
    required this.actions,
  });
  final int id;
  final String title;
  final DateTime updatedAt;
  final List<AiMessage> messages;
  final List<AiAction> actions;

  factory AiConversation.fromJson(Json j) => AiConversation(
    id: toInt(j['id']),
    title: j['title']?.toString() ?? '',
    updatedAt: toDate(j['updatedAt']) ?? DateTime.now(),
    messages: ((j['messages'] as List?) ?? const [])
        .map((e) => AiMessage.fromJson(e))
        .toList(),
    actions: ((j['actions'] as List?) ?? const [])
        .map((e) => AiAction.fromJson(e))
        .toList(),
  );
}

class AiMessage {
  const AiMessage({
    required this.id,
    required this.role,
    required this.text,
    this.toolCalls = const [],
    this.attachmentCount = 0,
  });
  final int id;

  /// user | assistant | tool
  final String role;
  final String text;
  final List<String> toolCalls;
  final int attachmentCount;

  bool get isUser => role == 'user';

  factory AiMessage.fromJson(Json j) => AiMessage(
    id: toInt(j['id']),
    role: j['role']?.toString() ?? 'assistant',
    text: j['text']?.toString() ?? '',
    toolCalls: ((j['toolCalls'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
    attachmentCount: ((j['attachmentIds'] as List?) ?? const []).length,
  );
}

/// Hành động AI đề xuất / đã thực hiện (bảng ai_actions).
class AiAction {
  const AiAction({
    required this.id,
    required this.tool,
    required this.riskLevel,
    required this.summary,
    required this.status,
    this.dependsOn,
    this.resultCode,
    this.expiresAt,
  });
  final int id;
  final String tool;

  /// read | write | destructive
  final String riskLevel;
  final String summary;

  /// proposed | executing | executed | rejected | failed | expired
  final String status;
  final int? dependsOn;
  final String? resultCode;
  final DateTime? expiresAt;

  bool get isPending =>
      status == 'proposed' &&
      (expiresAt == null || expiresAt!.isAfter(DateTime.now()));

  factory AiAction.fromJson(Json j) => AiAction(
    id: toInt(j['actionId'] ?? j['id']),
    tool: j['tool']?.toString() ?? '',
    riskLevel: j['riskLevel']?.toString() ?? 'write',
    summary: j['summary']?.toString() ?? '',
    status: j['status']?.toString() ?? 'proposed',
    dependsOn: j['dependsOn'] == null ? null : toInt(j['dependsOn']),
    resultCode: j['resultCode']?.toString(),
    expiresAt: toDate(j['expiresAt']),
  );
}

class AiChatResult {
  const AiChatResult(this.conversationId, this.reply, this.pendingActions);
  final int conversationId;
  final String reply;
  final List<AiAction> pendingActions;
}

class AiConversationDetail {
  const AiConversationDetail(this.conversation, this.messages, this.actions);
  final AiConversation conversation;
  final List<AiMessage> messages;
  final List<AiAction> actions;
}

/// Dữ liệu form cài đặt trợ lý AI.
class AiSettingsSubmitData {
  const AiSettingsSubmitData({required this.enabled, required this.autoExecuteLevel});
  final bool enabled;

  /// read | write
  final String autoExecuteLevel;
}

class AiSettings {
  const AiSettings({
    required this.enabled,
    required this.autoExecuteLevel,
    required this.dailyTokenLimit,
    required this.available,
  });
  final bool enabled;

  /// read | write
  final String autoExecuteLevel;
  final int dailyTokenLimit;

  /// Máy chủ đã cấu hình LLM chưa
  final bool available;
}

enum AiSuggestionType {
  food('food', 'Thực phẩm', AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  meal('meal', 'Bữa ăn', AppThemeColors.blueBadge, AppThemeColors.blueBadgeLabel),
  recipe('recipe', 'Thực đơn', AppThemeColors.purpleBadge, AppThemeColors.purpleBadgeLabel),
  shopping('shopping', 'Mua sắm', AppThemeColors.purpleBadge, AppThemeColors.purpleBadgeLabel),
  other('other', 'Khác', AppThemeColors.slateBadge, AppThemeColors.slateBadgeLabel);

  const AiSuggestionType(this.code, this.label, this.badgeColor, this.color);
  final String code;
  final String label;
  final AppThemeColor badgeColor;
  final AppThemeColor color;

  static AiSuggestionType of(String? code) => AiSuggestionType.values
      .firstWhere((l) => l.code == code, orElse: () => AiSuggestionType.other);
}

class AiSuggestion {
  const AiSuggestion(this.id, this.type, this.title);
  final int id;
  final AiSuggestionType type;
  final String title;

  factory AiSuggestion.fromJson(Json j) => AiSuggestion(
    toInt(j['id']),
    AiSuggestionType.of(j['type']?.toString()),
    j['title']?.toString() ?? '',
  );
}

class AiActionResult {
  const AiActionResult(this.actionId, this.status, this.message);
  final int actionId;
  final String status;
  final String message;

  factory AiActionResult.fromJson(Json j) => AiActionResult(
    toInt(j['actionId']),
    j['status']?.toString() ?? '',
    j['message']?.toString() ?? '',
  );
}
