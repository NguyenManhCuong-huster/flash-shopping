import '../../core/utils/app_theme_colors.dart';
import 'package:di_cho_tien_loi/features/food/food.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/base_modal_dialog.dart';
import '../../core/widgets/widgets_common.dart';
import 'admin_view_model.dart';

class AdminCatalogTab extends StatefulWidget {
  const AdminCatalogTab({super.key, required this.kind});

  final String kind;

  @override
  State<AdminCatalogTab> createState() => _AdminCatalogTabState();
}

class _AdminCatalogTabState extends State<AdminCatalogTab> {
  String get _label => widget.kind == 'category' ? 'danh mục' : 'đơn vị';

  @override
  void initState() {
    super.initState();
    context.read<AdminViewModel>().loadCatalog(widget.kind);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final items = vm.catalogItems(widget.kind);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Danh sách $_label',
            onPressed: vm.saving
                ? null
                : () async {
                    final name = await showBaseModalDialog(
                      context: context,
                      title: 'Thêm $_label mới',
                      subtitle: 'Nhập tên cho $_label mới',
                      label: 'Tên $_label',
                      validator: (v) => Validators.required(v, 'Tên'),
                    );
                    if (name != null && context.mounted) {
                      await runAction(
                        context,
                        () => vm.createCatalog(widget.kind, name),
                        success: 'Đã thêm $_label thành công.',
                      );
                    }
                  },
            subtitle: 'Thêm $_label mới',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.catalogLoading(widget.kind),
            error: vm.catalogError(widget.kind),
            isEmpty: items.isEmpty,
            onRetry: () => vm.loadCatalog(widget.kind),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildNamedItemCard(vm, item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNamedItemCard(AdminViewModel vm, NamedItem item) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item.name,
              style: TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: vm.saving
                    ? null
                    : () async {
                        final name = await showBaseModalDialog(
                          context: context,
                          title: 'Đổi tên $_label',
                          subtitle: 'Nhập tên mới cho $_label',
                          label: 'Tên $_label',
                          initial: item.name,
                          validator: (v) => Validators.required(v, 'Tên'),
                        );
                        if (name != null &&
                            name != item.name &&
                            context.mounted) {
                          await runAction(
                            context,
                            () =>
                                vm.renameCatalog(widget.kind, item.name, name),
                            success: 'Đã đổi tên $_label',
                          );
                        }
                      },
                icon: Icon(
                  LucideIcons.squarePen,
                  size: 24,
                  color: AppThemeColors.success.resolve(context),
                ),
              ),
              IconButton(
                onPressed: vm.saving
                    ? null
                    : () async {
                        if (await confirmDialog(
                              context: context,
                              icon: LucideIcons.trash2,
                              title: 'Xóa $_label',
                              message:
                                  'Xóa "${item.name}"? Không thể xóa nếu đang được thực phẩm sử dụng.',
                            ) &&
                            context.mounted) {
                          await runAction(
                            context,
                            () => vm.deleteCatalog(widget.kind, item.name),
                            success: 'Đã xóa',
                          );
                        }
                      },
                icon: Icon(
                  LucideIcons.trash2,
                  size: 24,
                  color: AppThemeColors.danger.resolve(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
