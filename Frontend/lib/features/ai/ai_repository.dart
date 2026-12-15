import 'dart:io';
import '../ai/ai.dart';
import '../../core/model_common.dart';
import '../../core/api_client.dart';

class AiRepository {
  AiRepository(this._api);
  final ApiClient _api;

  Future<List<AiConversation>> conversations() async =>
      asList((await _api.get('/ai/conversation', query: {'limit': 50})).map['conversations']).map(AiConversation.fromJson).toList();

  Future<AiConversationDetail> conversation(int id) async {
    final d = (await _api.get('/ai/conversation/$id', query: {'limit': 100})).map;
    return AiConversationDetail(
      AiConversation.fromJson(asJson(d['conversation'])),
      asList(d['messages']).map(AiMessage.fromJson).toList(),
      asList(d['actions']).map(AiAction.fromJson).toList(),
    );
  }

  Future<AiConversation> createConversation(String title) async {
    final d = (await _api.post('/ai/conversation', data: {'title': title})).map;
    return AiConversation.fromJson(asJson(d['conversation']));
  }

  Future<AiConversation> updateConversation(int id, {String? title}) async {
    final d = (await _api.put('/ai/conversation', data: {'conversationId': id, if (title != null) 'newTitle': title})).map;
    return AiConversation.fromJson(asJson(d['conversation']));
  }

  Future<void> deleteConversation(int id) => _api.delete('/ai/conversation', data: {'conversationId': id});

  Future<AiChatResult> chat({int? conversationId, required String message, List<int> attachmentIds = const [], String? screen}) async {
    final r = await _api.post('/ai/chat', data: {
      'conversationId': conversationId,
      'message': message,
      'attachmentIds': attachmentIds,
      'stream': false,
      'clientContext': {'screen': screen ?? 'ai_chat'},
    });
    final d = r.map;
    return AiChatResult(toInt(d['conversationId']), asJson(d['message'])['content']?.toString() ?? '', asList(d['pendingActions']).map(AiAction.fromJson).toList());
  }

  Future<int> uploadAttachment(File file) async => toInt((await _api.multipart('POST', '/ai/attachment', {}, file)).map['attachmentId']);

  Future<({bool allOk, List<AiActionResult> results})> confirm(List<int> actionIds) async {
    final r = await _api.post('/ai/action/confirm', data: {'actionIds': actionIds});
    return (allOk: r.code == '00423', results: asList(r.map['results']).map(AiActionResult.fromJson).toList());
  }

  Future<void> reject(List<int> actionIds, {String? reason}) => _api.post('/ai/action/reject', data: {'actionIds': actionIds, 'reason': reason});

  Future<AiSettings> settings() async {
    final d = (await _api.get('/ai/settings')).map;
    final s = asJson(d['settings']);
    return AiSettings(
      enabled: s['enabled'] == true,
      autoExecuteLevel: s['autoExecuteLevel']?.toString() ?? 'read',
      dailyTokenLimit: toInt(s['dailyTokenLimit']),
      available: d['aiAvailable'] == true,
    );
  }

  Future<void> updateSettings({bool? enabled, String? autoExecuteLevel}) =>
      _api.put('/ai/settings', data: {if (enabled != null) 'enabled': enabled, if (autoExecuteLevel != null) 'autoExecuteLevel': autoExecuteLevel});

  Future<List<AiSuggestion>> suggestions() async => asList((await _api.get('/ai/suggestion')).map['suggestions']).map(AiSuggestion.fromJson).toList();

  Future<List<AiSuggestion>> refreshSuggestions() async =>
      asList((await _api.post('/ai/suggestion/refresh')).map['suggestions']).map(AiSuggestion.fromJson).toList();

  Future<int> acceptSuggestion(int id) async => toInt((await _api.post('/ai/suggestion/accept', data: {'suggestionId': id})).map['conversationId']);

  Future<void> dismissSuggestion(int id) => _api.post('/ai/suggestion/dismiss', data: {'suggestionId': id});
}
