import 'package:flutter/material.dart';
<<<<<<< HEAD
import '../user/user.dart';
import '../../core/utils/validators.dart';
=======

import '../../core/api_client.dart';
import '../../core/utils/app_colors.dart';
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/widgets_common.dart';

<<<<<<< HEAD
/// Form nhập username thành viên cần thêm: chỉ thu thập dữ liệu và trả về [InviteMemberSubmitData].
class InviteMemberModal extends StatefulWidget {
  const InviteMemberModal({super.key, required this.currentUsernames});

  /// Username các thành viên hiện tại (chặn thêm trùng ngay tại form).
  final List<String> currentUsernames;
=======
/// UC02 - Trưởng nhóm thêm thành viên bằng tên người dùng (backend: POST /user/group/add).
/// Backend không có API tìm kiếm người dùng (bảo vệ thông tin cá nhân) => nhập chính xác username.
class InviteMemberModal extends StatefulWidget {
  const InviteMemberModal({super.key, required this.onAdd});

  /// Gọi API thêm thành viên; ném ApiException nếu lỗi (không tồn tại, đã ở nhóm khác...).
  final Future<void> Function(String username) onAdd;
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235

  @override
  State<InviteMemberModal> createState() => _InviteMemberModalState();
}

class _InviteMemberModalState extends State<InviteMemberModal> {
  final _form = GlobalKey<FormState>();
<<<<<<< HEAD
  final TextEditingController _usernameController = TextEditingController();

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      InviteMemberSubmitData(username: _usernameController.text.trim()),
    );
=======
  final _username = TextEditingController();
  bool _saving = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final username = _username.text.trim().replaceFirst(RegExp(r'^@'), '');
    setState(() => _saving = true);
    try {
      await widget.onAdd(username);
      if (!mounted) return;
      showMessage(context, 'Đã thêm @$username vào nhóm');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
  }

  @override
  void dispose() {
<<<<<<< HEAD
    _usernameController.dispose();
=======
    _username.dispose();
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
<<<<<<< HEAD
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
=======
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextFormField(
            labelText: 'Tên người dùng',
            hintText: 'Ví dụ: nguyenvana',
            controller: _username,
            validator: (v) {
              final s = (v ?? '').trim().replaceFirst(RegExp(r'^@'), '');
              if (!RegExp(r'^[A-Za-z0-9_.]{4,14}$').hasMatch(s)) {
                return 'Tên người dùng gồm 4-14 ký tự: chữ không dấu, số, dấu _ hoặc .';
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
              }
              return null;
            },
          ),
<<<<<<< HEAD
          const SizedBox(height: 16),
          PrimaryButton(
            saving: false,
            label: 'Thêm vào nhóm',
            onPressed: _submit,
=======
          const SizedBox(height: 8),
          const Text(
            'Người được thêm phải đã có tài khoản và chưa thuộc nhóm nào.',
            style: TextStyle(color: AppColor.gray600, fontSize: 13),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
          ),
          const SizedBox(height: 16),
          PrimaryButton(saving: _saving, label: 'Thêm vào nhóm', onPressed: _submit),
        ],
      ),
    );
  }
}
