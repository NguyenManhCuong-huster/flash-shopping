import 'dart:io';
import 'package:flutter/material.dart';
import 'ai_service.dart';
import 'ai.dart';
import '../../core/base_view_model.dart';

class AiConversationsViewModel extends BaseViewModel {
  AiConversationsViewModel(this._ai);
  final AiService _ai;

  List<AiConversation> conversations = [];
  AiSettings? settings;

  Future<void> _fetchData() async {
    settings = await _ai.settings();
    conversations = await _ai.conversations();
  }

  Future<void> load() => runLoad(() async {
    await _fetchData();
  });

  Future<void> refresh() async {
    try {
      await _fetchData();
      notifyListeners();
    } catch (_) {}
  }

  Future<AiConversation> createConversation(String title) => runSave(() async {
    final conversation = await _ai.createConversation(title.trim());
    conversations = [conversation, ...conversations];
    return conversation;
  });

  Future<void> updateSettings(AiSettingsSubmitData data) => runSave(() async {
    await _ai.updateSettings(
      enabled: data.enabled,
      autoExecuteLevel: data.autoExecuteLevel,
    );
    settings = await _ai.settings();
  });
}

class AiConversationDetailViewModel extends BaseViewModel {
  AiConversationDetailViewModel(
    this._aiService,
    this.conversationId, {
    this.onConversationDeleted,
  });
  final AiService _aiService;
  int conversationId;
  final VoidCallback? onConversationDeleted;

  List<AiMessage> messages = [];
  List<AiAction> actions = [];
  String title = 'Cuộc hội thoại mới';
  bool thinking = false;

  List<AiAction> get pending => actions.where((a) => a.isPending).toList();

  Future<void> load() => runLoad(() async {
    final d = await _aiService.conversation(conversationId);
    title = d.conversation.title;
    messages = d.messages.where((m) => m.role != 'tool').toList();
    actions = d.actions;
  });

  Future<void> send(String text, File? image) async {
    messages = [
      ...messages,
      AiMessage(
        id: -1,
        role: 'user',
        text: text,
        attachmentCount: image == null ? 0 : 1,
      ),
    ];
    thinking = true;
    notifyListeners();
    try {
      final r = await _aiService.send(
        conversationId: conversationId,
        message: text,
        image: image,
      );
      conversationId = r.conversationId;
      await load();
    } finally {
      thinking = false;
      notifyListeners();
    }
  }

  Future<({bool allOk, List<AiActionResult> results})> confirm(
    List<AiAction> list,
  ) => runSave(() async {
    final r = await _aiService.confirm(list);
    await load();
    return r;
  });

  Future<void> reject(List<AiAction> list) => runSave(() async {
    await _aiService.reject(list);
    await load();
  });

  Future<void> updateTitle(int conversationId, String newTitle) =>
      runSave(() async {
        await _aiService.updateConversation(conversationId, title: newTitle);
        title = newTitle;
        notifyListeners();
      });

  Future<void> delete(int conversationId) => runSave(() async {
    await _aiService.deleteConversation(conversationId);
    onConversationDeleted?.call();
  });
}
