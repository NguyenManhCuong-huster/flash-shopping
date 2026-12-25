import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'meal_plan.dart';
import '../shopping/shopping.dart';
import '../user/user.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/tab_bar.dart';

class AddMissingSubmitData {
  final int? sessionId;
  final String? newShoppingSessionName;
  final String? assignToMember;

  const AddMissingSubmitData({
    this.sessionId,
    this.newShoppingSessionName,
    this.assignToMember,
  });
}

class AddMissingIngredientModal extends StatefulWidget {
  const AddMissingIngredientModal({
    super.key,
    this.mealPlan,
    required this.incompleteShoppingSessions,
    required this.groupMembers,
    required this.date,
    required this.isLeader,
  });
  final MealPlan? mealPlan;
  final List<ShoppingSession> incompleteShoppingSessions;
  final List<Member> groupMembers;
  final DateTime date;
  final bool isLeader;

  @override
  State<AddMissingIngredientModal> createState() =>
      _AddMissingIngredientModalState();
}

class _AddMissingIngredientModalState extends State<AddMissingIngredientModal> {
  final _form = GlobalKey<FormState>();
  bool _createNewSession = true;
  int? _selectedSessionId;
  final TextEditingController _shoppingSessionNameController =
      TextEditingController();
  Member? _assignedMember;

  String get _defaultShoppingSessionName {
    final scope = widget.mealPlan == null ? 'ngày' : 'bữa ăn';
    return 'Nguyên liệu $scope ${FormatUtils.formatDate(widget.date)}';
  }

  bool get _canSubmit {
    if (!widget.isLeader) return false;
    if (_createNewSession) {
      return _shoppingSessionNameController.text.trim().isNotEmpty &&
          _assignedMember != null;
    }
    return _selectedSessionId != null;
  }

  @override
  void dispose() {
    _shoppingSessionNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTabBar(),
          const SizedBox(height: 16),
          if (_createNewSession) ...[
            CustomTextFormField(
              labelText: 'Tên phiên mua sắm',
              required: true,
              hintText: 'Nhập tên phiên mua sắm',
              controller: _shoppingSessionNameController,
              onChanged: (_) => setState(() {}),
              validator: (v) =>
                  Validators.required(v, 'Tên phiên mua sắm') ??
                  Validators.maxLength(v, 150, 'Tên phiên mua sắm'),
            ),
            const SizedBox(height: 16),
            _buildShoppingAssignmentSection(widget.groupMembers),
          ] else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemCount: widget.incompleteShoppingSessions.length,
              itemBuilder: (context, index) {
                final session = widget.incompleteShoppingSessions[index];
                return _buildShoppingSectionSelector(session);
              },
            ),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            saving: false,
            onPressed: widget.isLeader && _canSubmit
                ? () {
                    if (!_form.currentState!.validate()) return;
                    if (_createNewSession) {
                      Navigator.pop(
                        context,
                        AddMissingSubmitData(
                          newShoppingSessionName:
                              _shoppingSessionNameController.text
                                  .trim()
                                  .isNotEmpty
                              ? _shoppingSessionNameController.text.trim()
                              : _defaultShoppingSessionName,
                          assignToMember: _assignedMember?.username,
                        ),
                      );
                    } else {
                      Navigator.pop(
                        context,
                        AddMissingSubmitData(sessionId: _selectedSessionId),
                      );
                    }
                  }
                : null,
            label: 'Xác nhận',
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: TabBarWidget(
              label: 'Tạo phiên mới',
              isSelected: _createNewSession == true,
              onSelected: () => setState(() => _createNewSession = true),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TabBarWidget(
              label: 'Chọn phiên hiện có',
              isSelected: _createNewSession == false,
              onSelected: () => setState(() => _createNewSession = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingAssignmentSection(List<Member> members) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              'Phân công người mua',
              style: TextStyle(
                color: AppThemeColors.mutedText.resolve(context),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              LucideIcons.asterisk,
              size: 12,
              color: AppThemeColors.danger.resolve(context),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index];
              return _buildMemberSelector(member);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMemberSelector(Member member) {
    final isSelected = member == _assignedMember;
    return GestureDetector(
      onTap: () {
        setState(() {
          _assignedMember = isSelected ? null : member;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeColors.emeraldCard.resolve(context)
              : AppThemeColors.slateCard.resolve(context),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? AppThemeColors.emeraldBorder.resolve(context)
                : AppThemeColors.slateBorder.resolve(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppThemeColors.mutedBackground.resolve(context),
              child: Text(
                member.name.isNotEmpty ? member.name[0] : '',
                style: TextStyle(
                  color: AppThemeColors.text.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              member.name,
              style: TextStyle(
                color: isSelected
                    ? AppThemeColors.primary.resolve(context)
                    : AppThemeColors.mutedText.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Icon(
                LucideIcons.check,
                size: 24,
                color: AppThemeColors.primary.resolve(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildShoppingSectionSelector(ShoppingSession session) {
    final isSelected = _selectedSessionId == session.id;
    return GestureDetector(
      onTap: () => setState(() => _selectedSessionId = session.id),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeColors.emeraldCard.resolve(context)
              : AppThemeColors.slateCard.resolve(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppThemeColors.emeraldBorder.resolve(context)
                : AppThemeColors.slateBorder.resolve(context),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.name,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ngày tạo: ${FormatUtils.formatDate(session.createdAt)}',
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Icon(
              isSelected ? LucideIcons.checkCircle : LucideIcons.circle,
              size: 24,
              color: isSelected
                  ? AppThemeColors.emeraldBorder.resolve(context)
                  : AppThemeColors.slateBorder.resolve(context),
            ),
          ],
        ),
      ),
    );
  }
}
