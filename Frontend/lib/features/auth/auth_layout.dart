import 'package:flutter/material.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';

class AuthScaffoldLayout extends StatelessWidget {
  final Widget child;
  final IconData? icon;
  final String title;
  final String? subtitle;

  const AuthScaffoldLayout({
    super.key,
    required this.child,
    this.icon,
    this.title = '',
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Cuộn được: khi bàn phím hiện, màn hình thấp lại nhưng nội dung không bị tràn (bottom overflow);
        // khi đủ chỗ vẫn căn giữa như cũ nhờ minHeight = chiều cao khả dụng.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 32,
              ),
<<<<<<< HEAD
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppThemeColors.surface.resolve(context),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppThemeColors.shadow.resolve(context),
                          blurRadius: 4,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppThemeColors.emeraldCard.resolve(context),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              icon,
                              size: 32,
                              color: AppThemeColors.primary.resolve(context),
=======
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 240,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColor.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.gray200.withValues(alpha: 0.5),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),

                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            SizedBox(
                              height: 72,
                              width: 72,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColor.emerald100,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  icon,
                                  size: 48,
                                  color: AppColor.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColor.gray800,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColor.gray400,
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 16),
                          child,
                        ],
<<<<<<< HEAD
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppThemeColors.text.resolve(context),
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppThemeColors.muted.resolve(context),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        child,
                      ],
=======
                      ),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
