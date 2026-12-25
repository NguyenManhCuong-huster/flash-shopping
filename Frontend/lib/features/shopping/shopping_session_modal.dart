import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/validators.dart';
import 'shopping.dart';
import '../user/user.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';

/// Form tạo/sửa phiên mua sắm (trưởng nhóm): chỉ thu thập dữ liệu và trả về [ShoppingSessionSubmitData].
/// Người được giao chỉ chọn trong [members] (thành viên cùng nhóm); mặc định là [currentUsername].
class ShoppingSessionModal extends StatefulWidget {
  const ShoppingSessionModal({
    super.key,
    this.session,
    required this.members,
    this.currentUsername,
    this.initialName,
    this.submitLabel,
  });
  final ShoppingSession? session;
  final List<Member> members;
  final String? currentUsername;
  final String? initialName;
  final String? submitLabel;

  @override
  State<ShoppingSessionModal> createState() => _ShoppingSessionModalState();
}

class _ShoppingSessionModalState extends State<ShoppingSessionModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.initialName ?? widget.session?.name ?? '',
  );
  late final TextEditingController _noteController = TextEditingController(
    text: widget.session?.note ?? '',
  );
  late String? _assignee =
      widget.session?.assignedTo?.username ?? widget.currentUsername;

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (_assignee == null || _assignee!.isEmpty) {
      showToastMessage(context, 'Vui lòng chọn người mua.', error: true);
      return;
    }
    Navigator.pop(
      context,
      ShoppingSessionSubmitData(
        name: _nameController.text.trim(),
        assignToUsername: _assignee,
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomTextFormField(
            labelText: 'Tên phiên mua sắm',
            hintText: 'Nhập tên phiên mua sắm',
            controller: _nameController,
            validator: (v) =>
                Validators.required(v, 'Tên phiên mua sắm') ??
                Validators.maxLength(v, 150, 'Tên phiên mua sắm'),
          ),
          const SizedBox(height: 16),
          CustomTextFormField(
            labelText: 'Ghi chú (tùy chọn)',
            hintText: 'Nhập ghi chú cho phiên mua sắm (nếu cần)',
            controller: _noteController,
            maxLines: 3,
            maxLength: 1000,
          ),
          const SizedBox(height: 16),
          _buildShoppingAssignmentSection(widget.members),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: false,
            onPressed: _submit,
            label: widget.submitLabel ??
                (widget.session == null
                    ? 'Tạo phiên mua sắm'
                    : 'Lưu thay đổi'),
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
          height: 42,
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
    final isSelected = member.username == _assignee;
    return GestureDetector(
      onTap: () {
        setState(() {
          _assignee = isSelected ? null : member.username;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected ? AppThemeColors.emeraldCard.resolve(context) : AppThemeColors.slateCard.resolve(context),
          border: Border.all(
            color: isSelected ? AppThemeColors.emeraldBorder.resolve(context) : AppThemeColors.slateBorder.resolve(context),
          ),
          borderRadius: BorderRadius.circular(999),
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
            const SizedBox(width: 4),
            Text(
              member.name,
              style: TextStyle(
                color: isSelected ? AppThemeColors.primary.resolve(context) : AppThemeColors.mutedText.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 4),
              Icon(
                LucideIcons.check,
                size: 16,
                color: AppThemeColors.primary.resolve(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
