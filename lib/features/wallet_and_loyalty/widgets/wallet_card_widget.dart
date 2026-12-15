import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/models/config_model.dart';
import '../../../common/widgets/custom_directionality_widget.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/profile/providers/profile_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../features/wallet_and_loyalty/widgets/add_fund_dialogue_widget.dart';
import '../../../helper/price_converter_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class WalletCardWidget extends StatelessWidget {
  const WalletCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ConfigModel configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel!;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: JebnahTokens.brandRadialGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: JebnahTokens.navyDark.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Consumer<ProfileProvider>(
        builder: (context, profileProvider, _) {
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: JebnahTokens.green.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: JebnahIcon(
                              JebnahIcons.walletLine,
                              size: 20,
                              color: JebnahTokens.green,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          getTranslated('wallet_amount', context),
                          style: poppinsMedium.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomDirectionalityWidget(
                      child: Text(
                        PriceConverterHelper.convertPrice(
                          context,
                          profileProvider.userInfoModel?.walletBalance ?? 0,
                        ),
                        style: poppinsBold.copyWith(
                          fontSize: 28,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (configModel.isAddFundToWallet ?? false)
                ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const AddFundDialogueWidget(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: JebnahTokens.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    getTranslated('add_fund', context),
                    style: poppinsSemiBold.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
