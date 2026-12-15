import 'package:di_cho_tien_loi/core/widgets/info_row.dart';
import 'package:flutter/material.dart';
import 'ai.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/buttons/custom_switch.dart';
import '../../core/widgets/buttons/primary_button.dart';

/// Form cài đặt trợ lý AI: chỉ thu thập dữ liệu và trả về [AiSettingsSubmitData].
class AiSettingsModal extends StatefulWidget {
  const AiSettingsModal({super.key, required this.settings});
  final AiSettings settings;

  @override
  State<AiSettingsModal> createState() => _AiSettingsModalState();
}

class _AiSettingsModalState extends State<AiSettingsModal> {
  late bool _enabled = widget.settings.enabled;
  late bool _autoWrite = widget.settings.autoExecuteLevel == 'write';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomSwitch(
            title: 'Bật trợ lý AI',
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
          ),
          Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
          CustomSwitch(
            title: 'Tự động thực hiện thao tác tạo/sửa',
            value: _autoWrite,
            onChanged: (v) => setState(() => _autoWrite = v),
          ),
          Divider(height: 25, color: AppThemeColors.divider.resolve(context)),
          InfoRow(
            label: 'Hạn mức token mỗi ngày',
            value: '${widget.settings.dailyTokenLimit}',
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: false,
            label: 'Lưu cài đặt',
            onPressed: () => Navigator.pop(
              context,
              AiSettingsSubmitData(
                enabled: _enabled,
                autoExecuteLevel: _autoWrite ? 'write' : 'read',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
