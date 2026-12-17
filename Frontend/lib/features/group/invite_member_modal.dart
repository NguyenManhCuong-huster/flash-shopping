import 'package:flutter/material.dart';
import '../user/user.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/widgets_common.dart';

/// Form nhập username thành viên cần thêm: chỉ thu thập dữ liệu và trả về [InviteMemberSubmitData].
class InviteMemberModal extends StatefulWidget {
  const InviteMemberModal({super.key, required this.currentUsernames});

  /// Username các thành viên hiện tại (chặn thêm trùng ngay tại form).
  final List<String> currentUsernames;

  @override
  State<InviteMemberModal> createState() => _InviteMemberModalState();
}

class _InviteMemberModalState extends State<InviteMemberModal> {
  final _form = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      InviteMemberSubmitData(username: _usernameController.text.trim()),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextFormField(
            labelText: 'Tên người dùng',
            required: true,
            hintText: 'Nhập tên người dùng',
            controller: _usernameController,
            validator: (v) {
              final required = Validators.required(v, 'Tên người dùng');
              if (required != null) return required;
              final username = v!.trim().toLowerCase();
              if (widget.currentUsernames.any((u) => u.toLowerCase() == username)) {
                return 'Người dùng này đã ở trong nhóm';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: false,
            label: 'Thêm vào nhóm',
            onPressed: _submit,
          ),
          const SizedBox(height: 16),
          PrimaryButton(saving: false, label: 'Thêm vào nhóm', onPressed: _submit),
        ],
      ),
    );
  }
}
