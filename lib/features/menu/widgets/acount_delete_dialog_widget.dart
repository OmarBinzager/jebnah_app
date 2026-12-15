import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_loader_widget.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class AccountDeleteDialogWidget extends StatelessWidget {
  final bool isFailed;
  final double rotateAngle;
  final IconData icon;
  final String? title;
  final String? description;
  final Function onTapTrue;
  final String? onTapTrueText;
  final Function onTapFalse;
  final String? onTapFalseText;

  const AccountDeleteDialogWidget({
    super.key,
    this.isFailed = false,
    this.rotateAngle = 0,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTapFalse,
    required this.onTapTrue,
    this.onTapTrueText,
    this.onTapFalseText,
  });

  @override
  Widget build(BuildContext context) {
    final Color accentColor =
        isFailed ? JebnahTokens.rose : JebnahTokens.green;

    return Dialog(
      backgroundColor: JebnahTokens.card(context),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: JebnahTokens.border(context)),
      ),
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return Container(
            width: 350,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Transform.rotate(
                    angle: rotateAngle,
                    child: Icon(icon, size: 32, color: accentColor),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title ?? '',
                  textAlign: TextAlign.center,
                  style: poppinsBold.copyWith(
                    fontSize: Dimensions.fontSizeLarge,
                    color: JebnahTokens.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description ?? '',
                  textAlign: TextAlign.center,
                  style: poppinsRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: JebnahTokens.textMuted(context),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                if (authProvider.isLoading)
                  Center(child: CustomLoaderWidget(color: accentColor))
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => onTapFalse(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            side: BorderSide(
                              color: JebnahTokens.border(context),
                            ),
                          ),
                          child: Text(
                            onTapFalseText ?? '',
                            style: poppinsSemiBold.copyWith(
                              color: JebnahTokens.textPrimary(context),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => onTapTrue(),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: accentColor,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            onTapTrueText ?? '',
                            style: poppinsBold.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
