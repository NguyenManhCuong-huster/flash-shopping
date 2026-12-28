import 'package:di_cho_tien_loi/features/food/food.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/base_modal_dialog.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/tab_bar.dart';
import '../../core/widgets/widgets_common.dart';
import 'admin_service.dart';
import 'admin_view_model.dart';

class AdminCatalogPage extends StatelessWidget {
  const AdminCatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          AdminViewModel(context.read<AdminService>())..loadCatalog('category'),
      child: const _AdminCatalogView(),
    );
  }
}

class _AdminCatalogView extends StatefulWidget {
  const _AdminCatalogView();

  @override
  State<_AdminCatalogView> createState() => _AdminCatalogViewState();
}

class _AdminCatalogViewState extends State<_AdminCatalogView> {
  String _kind = 'category';
  String get _label => _kind == 'category' ? 'danh mục' : 'đơn vị';

  void _selectKind(String kind) {
    if (_kind == kind) return;
    setState(() => _kind = kind);
    context.read<AdminViewModel>().loadCatalog(kind);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final items = vm.catalogItems(_kind);
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => vm.refreshCatalog(_kind),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildTabBar(),
                        const SizedBox(height: 16),
                        _buildCatalogsSection(vm, items),
                        const SizedBox(height: 16),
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

  Widget _buildHeader() {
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
            'Danh mục và đơn vị',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButtonWidget(
            icon: LucideIcons.plus,
            onTap: () async {
              final name = await showBaseModalDialog(
                context: context,
                title: 'Thêm $_label mới',
                subtitle: 'Nhập tên cho $_label mới',
                label: 'Tên $_label',
                validator: (v) => Validators.required(v, 'Tên'),
              );
              if (name != null && mounted) {
                await runAction(
                  context,
                  () =>
                      context.read<AdminViewModel>().createCatalog(_kind, name),
                  success: 'Đã thêm $_label thành công.',
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: TabBarWidget(
              label: 'Danh mục',
              isSelected: _kind == 'category',
              onSelected: () => _selectKind('category'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TabBarWidget(
              label: 'Đơn vị',
              isSelected: _kind == 'unit',
              onSelected: () => _selectKind('unit'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogsSection(AdminViewModel vm, List<NamedItem> items) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Danh sách $_label',
            subtitle: '${items.length} $_label',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.catalogLoading(_kind),
            error: vm.catalogError(_kind),
            isEmpty: items.isEmpty,
            onRetry: () => vm.loadCatalog(_kind),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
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
                    if (name != null && name != item.name && mounted) {
                      await runAction(
                        context,
                        () => vm.renameCatalog(_kind, item.name, name),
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
          const SizedBox(width: 12),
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
                        mounted) {
                      await runAction(
                        context,
                        () => vm.deleteCatalog(_kind, item.name),
                        success: 'Đã xóa $_label',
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
    );
  }
}
