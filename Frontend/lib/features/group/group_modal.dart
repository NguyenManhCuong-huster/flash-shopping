import 'package:flutter/material.dart';
import '../user/user.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';

/// Form tạo/đổi tên nhóm: chỉ thu thập dữ liệu và trả về [GroupSubmitData] cho nơi gọi.
class GroupModal extends StatefulWidget {
  const GroupModal({super.key, this.group});
  final Group? group;

  @override
  State<GroupModal> createState() => _GroupModalState();
}

class _GroupModalState extends State<GroupModal> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.group?.name ?? '',
  );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, GroupSubmitData(name: _nameController.text.trim()));
  }

  @override
  void dispose() {
    _nameController.dispose();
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
            labelText: 'Tên nhóm',
            required: true,
            hintText: 'Nhập tên nhóm',
            controller: _nameController,
            validator: (v) =>
                Validators.required(v, 'Tên nhóm') ??
                Validators.maxLength(v, 100, 'Tên nhóm'),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: false,
            onPressed: _submit,
            label: widget.group == null ? 'Tạo nhóm' : 'Cập nhật',
          ),
        ],
      ),
    );
  }
}
