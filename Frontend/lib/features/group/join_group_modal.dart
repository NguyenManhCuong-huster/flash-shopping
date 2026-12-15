import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../user/user.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';

/// Form nhập mã nhóm: chỉ thu thập dữ liệu và trả về [JoinGroupSubmitData] cho nơi gọi.
class JoinGroupModal extends StatefulWidget {
  const JoinGroupModal({super.key});

  @override
  State<JoinGroupModal> createState() => _JoinGroupModalState();
}

class _JoinGroupModalState extends State<JoinGroupModal> {
  static final _codeRe = RegExp(r'^[A-Z0-9]{6,8}$');
  final _form = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      JoinGroupSubmitData(groupCode: _codeController.text.trim().toUpperCase()),
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          CustomTextFormField(
            labelText: 'Mã nhóm',
            required: true,
            hintText: 'Nhập mã gồm 6-8 ký tự',
            controller: _codeController,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
              LengthLimitingTextInputFormatter(8),
            ],
            validator: (v) {
              final code = v?.trim().toUpperCase() ?? '';
              if (code.isEmpty) return 'Vui lòng nhập mã nhóm';
              if (!_codeRe.hasMatch(code)) return 'Mã nhóm gồm 6-8 ký tự chữ hoặc số';
              return null;
            },
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: false,
            onPressed: _submit,
            label: 'Tham gia nhóm',
          ),
        ],
      ),
    );
  }
}
