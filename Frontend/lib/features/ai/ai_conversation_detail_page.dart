import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:image_picker/image_picker.dart';

import 'ai_service.dart';
import 'ai.dart';
import 'ai_view_model.dart';
import '../../core/api_client.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/base_modal_dialog.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/app_input_decoration.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/widgets_common.dart';

/// Cuộc hội thoại với trợ lý AI. Thao tác ghi do AI đề xuất hiện dạng thẻ chờ xác nhận.
class AiConversationDetailPage extends StatelessWidget {
  const AiConversationDetailPage({super.key, required this.conversationId});
  final int conversationId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => AiConversationDetailViewModel(
      c.read<AiService>(),
      conversationId,
      onConversationDeleted: () {
        if (!context.mounted) return;
        Navigator.pop(context);
      },
    )..load(),
    child: const _AIConversationDetailView(),
  );
}

class _AIConversationDetailView extends StatefulWidget {
  const _AIConversationDetailView();
  @override
  State<_AIConversationDetailView> createState() =>
      _AIConversationDetailViewState();
}

class _AIConversationDetailViewState extends State<_AIConversationDetailView> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  File? _image;

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients)
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
  });

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final vm = context.read<AiConversationDetailViewModel>();
    final image = _image;
    _input.clear();
    setState(() => _image = null);
    _toBottom();
    try {
      await vm.send(text, image);
      _toBottom();
    } on ApiException catch (e) {
      if (!mounted) return;
      _input.text = text; // giữ lại nội dung để gửi lại
      setState(() => _image = image);
      showToastMessage(context, e.message, error: true);
      vm.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AiConversationDetailViewModel>();
    final conversationId = vm.conversationId;
    final messages = vm.messages;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, vm, conversationId),
              const SizedBox(height: 16),
              Expanded(child: _buildChatMessageSection(vm, messages)),
              _buildChatActionSection(vm),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AiConversationDetailViewModel vm,
    int conversationId,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButtonWidget(
            icon: LucideIcons.arrowLeft,
            onTap: () {
              Navigator.pop(context);
            },
          ),
          Flexible(
            child: TextButton(
              onPressed: () async {
                final newTitle = await showBaseModalDialog(
                  context: context,
                  title: 'Đổi tên cuộc hội thoại',
                  subtitle: 'Nhập tên mới cho cuộc hội thoại',
                  label: 'Tên cuộc hội thoại',
                  initial: vm.title,
                );
                if (!context.mounted ||
                    newTitle == null ||
                    newTitle.trim().isEmpty ||
                    newTitle.trim() == vm.title) {
                  return;
                }
                await runAction(
                  context,
                  () => vm.updateTitle(conversationId, newTitle.trim()),
                  success: 'Đã đổi tên cuộc hội thoại',
                );
              },
              child: Text(
                vm.title,
                style: TextStyle(
                  color: AppThemeColors.text.resolve(context),
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.trash2,
            onTap: () async {
              final ok = await confirmDialog(
                context: context,
                title: 'Xóa cuộc hội thoại',
                icon: LucideIcons.trash2,
                message: 'Bạn có chắc chắn muốn xóa cuộc hội thoại này?',
              );
              if (!ok) return;
              await vm.delete(conversationId);
              if (!context.mounted) return;
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChatActionSection(AiConversationDetailViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_image != null) ...[
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    _image!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Ảnh đính kèm',
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: () => setState(() => _image = null),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Divider(height: 17, color: AppThemeColors.divider.resolve(context)),
          ],
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: vm.thinking
                      ? null
                      : () async {
                          final src =
                              await showBaseModalBottomSheet<ImageSource>(
                                context: context,
                                title: 'Chọn nguồn ảnh',
                                icon: LucideIcons.upload,
                                subtitle: 'Chọn một nguồn để tải ảnh lên',
                                isScrollable: false,
                                child: SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => Navigator.pop(
                                          context,
                                          ImageSource.camera,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            children: [
                                              Icon(
                                                LucideIcons.camera,
                                                size: 24,
                                                color: AppThemeColors.primary
                                                    .resolve(context),
                                              ),
                                              const SizedBox(width: 16),
                                              Text(
                                                'Chụp ảnh',
                                                style: TextStyle(
                                                  color: AppThemeColors.text
                                                      .resolve(context),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => Navigator.pop(
                                          context,
                                          ImageSource.gallery,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            children: [
                                              Icon(
                                                LucideIcons.image,
                                                size: 24,
                                                color: AppThemeColors.primary
                                                    .resolve(context),
                                              ),
                                              const SizedBox(width: 16),
                                              Text(
                                                'Chọn từ thư viện',
                                                style: TextStyle(
                                                  color: AppThemeColors.text
                                                      .resolve(context),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                          if (src == null) return;
                          final x = await ImagePicker().pickImage(
                            source: src,
                            maxWidth: 1600,
                            imageQuality: 80,
                          );
                          if (x != null) setState(() => _image = File(x.path));
                        },
                  icon: Icon(
                    LucideIcons.camera,
                    size: 24,
                    color: AppThemeColors.primary.resolve(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _input,
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: 'Hỏi gì đó...',
                      hintStyle: TextStyle(
                        color: AppThemeColors.mutedText.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      filled: false,
                    ),
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: vm.thinking ? null : _send,
                  style: IconButton.styleFrom(
                    backgroundColor: vm.thinking
                        ? AppThemeColors.slateCard.resolve(context)
                        : AppThemeColors.primary.resolve(context),
                    foregroundColor: vm.thinking
                        ? AppThemeColors.mutedText.resolve(context)
                        : AppColor.white,
                  ),
                  icon: Icon(LucideIcons.sendHorizontal),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatMessageSection(
    AiConversationDetailViewModel vm,
    List<AiMessage> messages,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: AsyncSection(
        loading: vm.loading,
        error: vm.loadError,
        isEmpty: messages.isEmpty,
        onRetry: vm.load,
        emptyText: 'Hôm nay bạn muốn Pani giúp gì?',
        child: ListView.separated(
          shrinkWrap: true,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount:
              messages.length +
              (vm.thinking ? 1 : 0) +
              (vm.pending.isNotEmpty ? 1 : 0),
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          controller: _scroll,
          itemBuilder: (context, index) {
            if (index < messages.length)
              return _buildMessageCard(messages[index]);
            if (vm.thinking && index == messages.length) {
              return const Padding(
                padding: EdgeInsets.all(6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Text('Trợ lý đang xử lý...'),
                  ],
                ),
              );
            }
            if (vm.pending.isNotEmpty &&
                index == messages.length + (vm.thinking ? 1 : 0)) {
              return _buildActionConfirmationCard(context, vm);
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildMessageCard(AiMessage message) {
    if (message.text.isEmpty) return const SizedBox();
    final user = message.isUser;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: user
              ? AppThemeColors.primary.resolve(context)
              : AppColor.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppThemeColors.shadow.resolve(context),
              blurRadius: 2,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.attachmentCount > 0)
              Text(
                '[${message.attachmentCount} ảnh]',
                style: TextStyle(
                  color: user
                      ? AppColor.white
                      : AppThemeColors.mutedText.resolve(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            Text(
              message.text,
              style: TextStyle(
                color: user
                    ? AppColor.white
                    : AppThemeColors.text.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Thẻ xác nhận: thao tác ghi/xóa AI đề xuất chỉ chạy khi người dùng đồng ý (hết hạn sau 15 phút).
  Widget _buildActionConfirmationCard(
    BuildContext context,
    AiConversationDetailViewModel vm,
  ) {
    final pending = vm.pending;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.amberCard.resolve(context),
        border: Border.all(color: AppThemeColors.amberBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hành động chờ bạn xác nhận',
            style: TextStyle(
              color: AppThemeColors.secondary.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          for (final a in pending)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    a.riskLevel == 'destructive'
                        ? Icons.delete_outline
                        : Icons.edit_note,
                    size: 18,
                    color: a.riskLevel == 'destructive'
                        ? AppColor.danger
                        : AppThemeColors.primary.resolve(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${a.summary}${a.dependsOn != null ? ' (sau #${a.dependsOn})' : ''}',
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlineButton(
                  onPressed: vm.saving
                      ? null
                      : () => runAction(
                          context,
                          () => vm.reject(pending),
                          success: 'Đã từ chối',
                        ),
                  backgroundColor: AppColor.white,
                  label: 'Từ chối tất cả (${pending.length})',
                  labelColor: AppColor.amber500,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlineButton(
                  onPressed: vm.saving
                      ? null
                      : () async {
                          final r = await runAction(
                            context,
                            () => vm.confirm(pending),
                          );
                          if (r == null || !context.mounted) return;
                          if (r.allOk) {
                            showToastMessage(
                              context,
                              'Đã thực hiện ${r.results.length} hành động',
                            );
                          } else {
                            final failed = r.results
                                .where((x) => x.status != 'executed')
                                .map((x) => '#${x.actionId}: ${x.message}')
                                .join('\n');
                            showToastMessage(
                              context,
                              'Một số hành động chưa thực hiện được:\n$failed',
                              error: true,
                            );
                          }
                        },
                  backgroundColor: AppColor.secondary,
                  label: 'Đồng ý tất cả (${pending.length})',
                  labelColor: AppColor.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
