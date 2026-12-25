import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/utils/app_theme_colors.dart';
import 'app_input_decoration.dart';

class CustomTextFormField extends StatelessWidget {
  final IconData? labelIcon;
  final String? labelText;
  final bool? required;
  final String? hintText;
  final TextEditingController? controller;
  final bool readOnly;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFieldSubmitted;
  final IconData? prefixIcon;
  final String? prefixText;
  final IconData? suffixIcon;
  final VoidCallback? suffixIconOnTap;
  final String? suffixText;
  final int maxLines;
  final FocusNode? focusNode;
  final bool obscureText;
  final bool? hasError;
  final String? errorText;
  final String? Function(String?)? validator;
  final AutovalidateMode? autovalidateMode;
  final int? maxLength;
  final TextAlign? textAlign;
  final TextStyle? style;
  final String? counterText;

  const CustomTextFormField({
    super.key,
    this.labelIcon,
    this.labelText,
    this.required,
    this.hintText,
    this.controller,
    this.inputFormatters,
    this.readOnly = false,
    this.keyboardType,
    this.onTap,
    this.onChanged,
    this.onFieldSubmitted,
    this.prefixIcon,
    this.prefixText,
    this.suffixIcon,
    this.suffixIconOnTap,
    this.suffixText,
    this.maxLines = 1,
    this.focusNode,
    this.obscureText = false,
    this.hasError,
    this.errorText,
    this.validator,
    this.autovalidateMode,
    this.maxLength,
    this.textAlign,
    this.style,
    this.counterText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onTap: onTap,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted != null
              ? (_) => onFieldSubmitted!()
              : null,
          maxLines: maxLines,
          maxLength: maxLength,
          focusNode: focusNode,
          obscureText: obscureText,
          validator: validator,
          autovalidateMode: autovalidateMode,
          decoration: AppInputDecoration.build(
            context,
            labelText: labelText,
            hintText: hintText,
            prefixIcon: prefixIcon,
            prefixText: prefixText,
            suffixIcon: suffixIcon,
            suffixIconOnTap: suffixIconOnTap,
            suffixText: suffixText,
            hasError: hasError,
            hasValidator: validator != null,
            counterText: counterText,
            maxLines: maxLines,
            maxLength: maxLength,
          ),
          textAlign: textAlign ?? TextAlign.start,
          style:
              style ??
              TextStyle(
                color: AppThemeColors.text.resolve(context),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
        ),
        if (hasError == true && errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              errorText!,
              style: TextStyle(
                color: AppThemeColors.danger.resolve(context),
                fontSize: 12,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }
}
