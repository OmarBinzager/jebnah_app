import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/providers/localization_provider.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class LanguageDialogWidget extends StatefulWidget {
  const LanguageDialogWidget({super.key});

  @override
  State<LanguageDialogWidget> createState() => _LanguageDialogWidgetState();
}

class _LanguageDialogWidgetState extends State<LanguageDialogWidget> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex =
        Provider.of<LocalizationProvider>(
          context,
          listen: false,
        ).getCurrentLanguageIndex() ??
        0;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: JebnahTokens.card(context),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: JebnahTokens.border(context)),
      ),
      child: Container(
        width: 360,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: JebnahTokens.greenTint(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: JebnahIcon(
                        JebnahIcons.globeLine,
                        size: 20,
                        color: JebnahTokens.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          getTranslated('language', context),
                          style: poppinsBold.copyWith(
                            fontSize: Dimensions.fontSizeLarge,
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          getTranslated('choose_language_hint', context),
                          style: poppinsRegular.copyWith(
                            fontSize: Dimensions.fontSizeExtraSmall,
                            color: JebnahTokens.textMuted(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: JebnahTokens.border(context)),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(14),
              itemCount: AppConstants.languages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final language = AppConstants.languages[index];
                final bool isSelected = _selectedIndex == index;

                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? JebnahTokens.greenTint(context)
                          : JebnahTokens.surface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? JebnahTokens.green
                            : JebnahTokens.border(context),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? JebnahTokens.green.withValues(alpha: 0.16)
                                : JebnahTokens.card(context),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? JebnahTokens.green
                                  : JebnahTokens.border(context),
                            ),
                          ),
                          child: Text(
                            (language.languageCode ?? '').toUpperCase(),
                            style: poppinsBold.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: isSelected
                                  ? JebnahTokens.green
                                  : JebnahTokens.textPrimary(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            language.languageName ?? '',
                            style: poppinsSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: JebnahTokens.textPrimary(context),
                            ),
                          ),
                        ),
                        Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: isSelected
                              ? JebnahTokens.green
                              : JebnahTokens.textMuted(context),
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            Divider(height: 1, color: JebnahTokens.border(context)),
            const SizedBox(height: 14),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: BorderSide(color: JebnahTokens.border(context)),
                      ),
                      child: Text(
                        getTranslated('cancel', context),
                        style: poppinsSemiBold.copyWith(
                          color: JebnahTokens.textPrimary(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final selected = AppConstants.languages[_selectedIndex];
                        Provider.of<LocalizationProvider>(
                          context,
                          listen: false,
                        ).setLanguage(
                          Locale(
                            selected.languageCode!,
                            selected.countryCode,
                          ),
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: JebnahTokens.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        getTranslated('ok', context),
                        style: poppinsBold.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
