import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_button_widget.dart';
import '../../../common/widgets/custom_loader_widget.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../features/wallet_and_loyalty/providers/wallet_provider.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/dialog_helper.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../main.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';

class ConvertMoneyWidget extends StatefulWidget {
  const ConvertMoneyWidget({super.key});

  @override
  State<ConvertMoneyWidget> createState() => _ConvertMoneyWidgetState();
}

class _ConvertMoneyWidgetState extends State<ConvertMoneyWidget> {
  final TextEditingController _pointController = TextEditingController();

  @override
  void dispose() {
    _pointController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel;

    final List<String?> noteList = [
      getTranslated('only_earning_point_can_converted', context),
      '${configModel!.loyaltyPointExchangeRate} ${getTranslated('point', context)} ${getTranslated('remain', context)} ${PriceConverterHelper.convertPrice(context, 1)}',
      getTranslated('once_you_convert_the_point', context),
      getTranslated('point_can_use_for_get_bonus_money', context),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          getTranslated('enters_point_amount', context),
          style: poppinsBold.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: JebnahTokens.textPrimary(context),
          ),
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: JebnahTokens.card(context),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: JebnahTokens.border(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                getTranslated('convert_point_to_wallet_money', context),
                textAlign: TextAlign.center,
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: JebnahTokens.green,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: ResponsiveHelper.isDesktop(context)
                    ? 260
                    : size.width * 0.65,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: JebnahTokens.surfaceMuted(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: JebnahTokens.border(context)),
                ),
                child: TextField(
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  controller: _pointController,
                  textAlignVertical: TextAlignVertical.center,
                  textAlign: TextAlign.center,
                  style: poppinsBold.copyWith(
                    fontSize: 24,
                    color: JebnahTokens.textPrimary(context),
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    hintText: 'ex: 300',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintStyle: poppinsMedium.copyWith(
                      fontSize: 20,
                      color: JebnahTokens.textMuted(
                        context,
                      ).withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: JebnahTokens.greenTint(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: JebnahTokens.green.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${getTranslated('note', context)}:',
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
              const SizedBox(height: 8),
              ...noteList.map(
                (note) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(
                          Icons.circle,
                          size: 6,
                          color: JebnahTokens.green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          note!,
                          style: poppinsRegular.copyWith(
                            color: JebnahTokens.textMuted(context),
                            fontSize: Dimensions.fontSizeSmall,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Consumer<WalletAndLoyaltyProvider>(
          builder: (context, walletProvider, _) {
            return walletProvider.isLoading
                ? const Center(
                    child: CustomLoaderWidget(color: JebnahTokens.green),
                  )
                : CustomButtonWidget(
                    backgroundColor: JebnahTokens.green,
                    borderRadius: 14,
                    height: 52,
                    buttonText: getTranslated('convert_point', context),
                    onPressed: () {
                      if (profileProvider.userInfoModel?.point == null ||
                          (profileProvider.userInfoModel?.point != null &&
                              profileProvider.userInfoModel!.point! < 1)) {
                        showCustomSnackBarHelper(
                          getTranslated('insufficient_point', context),
                        );
                      } else if (_pointController.text.isEmpty) {
                        showCustomSnackBarHelper(
                          getTranslated('please_enter_your_point', context),
                        );
                      } else {
                        int point = int.parse(_pointController.text.trim());

                        if (point < configModel.loyaltyPointMinimumPoint!) {
                          showCustomSnackBarHelper(
                            '${getTranslated('please_exchange_more_then', context)} ${configModel.loyaltyPointMinimumPoint} ${getTranslated('points', context)}',
                          );
                        } else {
                          walletProvider
                              .pointToWallet(point, false)
                              .then(
                                (isSuccess) => openDialog(
                                  Container(
                                    padding: const EdgeInsets.all(22),
                                    width: ResponsiveHelper.isDesktop(
                                      Get.context!,
                                    )
                                        ? 440
                                        : size.width * 0.88,
                                    decoration: BoxDecoration(
                                      color: JebnahTokens.card(Get.context!),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: JebnahTokens.border(
                                          Get.context!,
                                        ),
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                color: (isSuccess
                                                        ? JebnahTokens.green
                                                        : JebnahTokens.rose)
                                                    .withValues(alpha: 0.12),
                                                shape: BoxShape.circle,
                                              ),
                                              padding: const EdgeInsets.all(14),
                                              child: Image.asset(
                                                Images.convertedImage,
                                                color: isSuccess
                                                    ? JebnahTokens.green
                                                    : JebnahTokens.rose,
                                              ),
                                            ),
                                            const SizedBox(height: 14),
                                            Text(
                                              getTranslated(
                                                'loyalty_point_converted_to',
                                                Get.context!,
                                              ),
                                              textAlign: TextAlign.center,
                                              style: poppinsBold.copyWith(
                                                color: JebnahTokens.textPrimary(
                                                  Get.context!,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              getTranslated(
                                                isSuccess
                                                    ? 'successfully'
                                                    : 'failed',
                                                Get.context!,
                                              ),
                                              style: poppinsBold.copyWith(
                                                color: isSuccess
                                                    ? JebnahTokens.green
                                                    : JebnahTokens.rose,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            ElevatedButton(
                                              onPressed: () {
                                                if (isSuccess) {
                                                  walletProvider
                                                      .setCurrentTabButton(2);
                                                }
                                                _pointController.clear();
                                                Navigator.of(context).pop();
                                              },
                                              style: ElevatedButton.styleFrom(
                                                elevation: 0,
                                                backgroundColor: isSuccess
                                                    ? JebnahTokens.green
                                                    : JebnahTokens.rose,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 24,
                                                      vertical: 11,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                              ),
                                              child: Text(
                                                getTranslated(
                                                  isSuccess
                                                      ? 'check_history'
                                                      : 'go_back',
                                                  Get.context!,
                                                ),
                                                style: poppinsBold.copyWith(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Positioned(
                                          top: 0,
                                          right: 0,
                                          child: InkWell(
                                            onTap: () {
                                              _pointController.clear();
                                              Navigator.of(context).pop();
                                            },
                                            child: Icon(
                                              Icons.close_rounded,
                                              color: JebnahTokens.textMuted(
                                                Get.context!,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  isDismissible: false,
                                  willPop: false,
                                ),
                              );
                        }
                      }
                    },
                  );
          },
        ),
      ],
    );
  }
}
