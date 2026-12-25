import 'dart:io';
import 'ai.dart';
import 'ai_repository.dart';

/// Trợ lý AI: hội thoại, xác nhận hành động, cài đặt, gợi ý chủ động.
class AiService {
  AiService(this._aiRepo);
  final AiRepository _aiRepo;

  Future<List<AiConversation>> conversations() => _aiRepo.conversations();
  Future<AiConversationDetail> conversation(int id) => _aiRepo.conversation(id);
  Future<AiConversation> createConversation(String title) => _aiRepo.createConversation(title.trim());
  Future<AiConversation> updateConversation(int id, {String? title}) => _aiRepo.updateConversation(id, title: title?.trim());
  Future<void> deleteConversation(int id) => _aiRepo.deleteConversation(id);

  Future<AiChatResult> send({int? conversationId, required String message, File? image}) async {
    final attachments = <int>[];
    if (image != null) attachments.add(await _aiRepo.uploadAttachment(image));
    return _aiRepo.chat(conversationId: conversationId, message: message.trim(), attachmentIds: attachments);
  }

  Future<({bool allOk, List<AiActionResult> results})> confirm(List<AiAction> actions) => _aiRepo.confirm(actions.map((a) => a.id).toList());
  Future<void> reject(List<AiAction> actions) => _aiRepo.reject(actions.map((a) => a.id).toList());

  Future<AiSettings> settings() => _aiRepo.settings();
  Future<void> updateSettings({bool? enabled, String? autoExecuteLevel}) => _aiRepo.updateSettings(enabled: enabled, autoExecuteLevel: autoExecuteLevel);

  Future<List<AiSuggestion>> suggestions() => _aiRepo.suggestions();
  Future<List<AiSuggestion>> refreshSuggestions() => _aiRepo.refreshSuggestions();
  Future<int> acceptSuggestion(AiSuggestion s) => _aiRepo.acceptSuggestion(s.id);
  Future<void> dismissSuggestion(AiSuggestion s) => _aiRepo.dismissSuggestion(s.id);
}
