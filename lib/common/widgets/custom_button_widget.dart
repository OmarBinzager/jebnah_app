import 'package:flutter/material.dart';
import '../../../../localization/language_constraints.dart';
import '../../../../theme/jebnah_design_tokens.dart';
import '../../../../utill/dimensions.dart';
import '../../../../utill/styles.dart';

class CustomButtonWidget extends StatelessWidget {
  final String? buttonText;
  final Function? onPressed;
  final double margin;
  final Color? textColor;
  final Color? borderColor;
  final Color? backgroundColor;
  final double borderRadius;
  final double? width;
  final double? height;
  final IconData? icon;
  final TextStyle? textStyle;
  final bool isLoading;

  const CustomButtonWidget({
    super.key,
    required this.buttonText,
    required this.onPressed,
    this.margin = 0,
    this.textColor,
    this.borderRadius = 12,
    this.backgroundColor,
    this.width,
    this.height,
    this.icon,
    this.textStyle,
    this.isLoading = false,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final Color effectiveBg = backgroundColor ??
        (onPressed == null
            ? JebnahTokens.textMuted(context).withValues(alpha: 0.4)
            : Theme.of(context).primaryColor);

    final Color effectiveTextColor = textColor ?? Colors.white;

    return Padding(
      padding: EdgeInsets.all(margin),
      child: TextButton(
        onPressed: isLoading ? null : onPressed as void Function()?,
        style: TextButton.styleFrom(
          backgroundColor: effectiveBg,
          foregroundColor: effectiveTextColor,
          minimumSize: Size(width ?? Dimensions.webScreenWidth, height ?? 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          side: borderColor != null
              ? BorderSide(color: borderColor!, width: 1)
              : null,
        ),
        child: isLoading
            ? Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 2,
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Flexible(
                      child: Text(
                        getTranslated('loading', context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: poppinsMedium.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: Dimensions.paddingSizeExtraSmall,
                      ),
                      child: Icon(
                        icon,
                        color: effectiveTextColor,
                        size: 20,
                      ),
                    ),
                  Flexible(
                    child: Text(
                      buttonText ?? '',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle ??
                          poppinsSemiBold.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: effectiveTextColor,
                          ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
