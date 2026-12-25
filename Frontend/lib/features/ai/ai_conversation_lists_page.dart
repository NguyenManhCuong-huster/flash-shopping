import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'ai_service.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/info_box.dart';
import '../../core/widgets/widgets_common.dart';
import 'ai.dart';
import 'ai_conversation_detail_page.dart';
import 'ai_view_model.dart';
import 'ai_settings_modal.dart';

class AiConversationsPage extends StatelessWidget {
  const AiConversationsPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => AiConversationsViewModel(c.read<AiService>())..load(),
    child: const _AIConversationsView(),
  );
}

class _AIConversationsView extends StatefulWidget {
  const _AIConversationsView();

  @override
  State<_AIConversationsView> createState() => _AIConversationsViewState();
}

class _AIConversationsViewState extends State<_AIConversationsView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AiConversationsViewModel>();
    final s = vm.settings;
    final conversations = vm.conversations;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final conversation = await vm.createConversation(
              'Cuộc hội thoại mới',
            );
            if (!context.mounted) return;
            await pushPage(
              context,
              AiConversationDetailPage(conversationId: conversation.id),
            );
          },
          backgroundColor: AppColor.emerald500,
          icon: const Icon(
            LucideIcons.messageSquare,
            size: 24,
            color: AppColor.white,
          ),
          label: const Text(
            'Hỏi Pani',
            style: TextStyle(
              color: AppColor.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, vm),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: vm.refresh,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (s != null && !s.available)
                          InfoBox(
                            text:
                                'Máy chủ chưa cấu hình khóa API cho trợ lý AI (AI_API_KEY). Gợi ý chủ động và xác nhận hành động vẫn dùng được.',
                          ),
                        const SizedBox(height: 16),
                        _buildAIConversationsSection(vm, conversations),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AiConversationsViewModel vm) {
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
          Text(
            'Trợ lý AI Pani',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.slidersHorizontal,
            onTap: () async {
              final settings = vm.settings;
              if (settings == null) return;
              final submitData =
                  await showBaseModalBottomSheet<AiSettingsSubmitData>(
                    context: context,
                    title: 'Cài đặt trợ lý AI',
                    icon: LucideIcons.settings,
                    subtitle: 'Cấu hình các tùy chọn cho trợ lý AI',
                    isScrollable: false,
                    child: AiSettingsModal(settings: settings),
                  );
              if (submitData == null || !context.mounted) return;

              await runAction(context, () async {
                await vm.updateSettings(submitData);
                return true;
              }, success: 'Đã lưu cài đặt trợ lý AI');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAIConversationsSection(
    AiConversationsViewModel vm,
    List<AiConversation> conversations,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: AsyncSection(
        loading: vm.loading,
        error: vm.loadError,
        isEmpty: conversations.isEmpty,
        onRetry: vm.load,
        emptyText:
            'Chưa có cuộc hội thoại nào. Nhấn nút "Hỏi trợ lý" để bắt đầu.',
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: conversations.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final conversation = conversations[index];
            return _buildAIConversationCard(vm, conversation);
          },
        ),
      ),
    );
  }

  Widget _buildAIConversationCard(
    AiConversationsViewModel vm,
    AiConversation conversation,
  ) {
    return GestureDetector(
      onTap: () async {
        await pushPage(
          context,
          AiConversationDetailPage(conversationId: conversation.id),
        );
        vm.load();
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppThemeColors.surface.resolve(context),
          border: Border.all(
            color: AppThemeColors.slateBorder.resolve(context),
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppThemeColors.shadow.resolve(context),
              blurRadius: 2,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppThemeColors.emeraldCard.resolve(context),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                LucideIcons.messageSquare,
                size: 16,
                color: AppThemeColors.primary.resolve(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.title,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    FormatUtils.relativeTime(conversation.updatedAt),
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              LucideIcons.chevronRight,
              size: 24,
              color: AppThemeColors.mutedBackground.resolve(context),
            ),
          ],
        ),
      ),
    );
  }
}
