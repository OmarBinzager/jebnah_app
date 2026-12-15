import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/widgets/custom_asset_image_widget.dart';
import '../../../features/wallet_and_loyalty/providers/wallet_provider.dart';
import '../../../features/wallet_and_loyalty/screens/wallet_screen.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class TabButtonWidget extends StatelessWidget {
  final TabButtonModel? tabButtonModel;
  const TabButtonWidget({super.key, this.tabButtonModel});

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletAndLoyaltyProvider>(
      builder: (context, walletProvider, _) {
        final int index = tabButtonList.indexOf(tabButtonModel);
        final bool isSelected = walletProvider.selectedTabButtonIndex == index;
        final Color selectedBg = JebnahTokens.isDark(context)
            ? JebnahTokens.green
            : JebnahTokens.navyDark;

        return GestureDetector(
          onTap: () => walletProvider.setCurrentTabButton(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              color: isSelected ? selectedBg : JebnahTokens.card(context),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? selectedBg : JebnahTokens.border(context),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomAssetImageWidget(
                  tabButtonModel!.buttonIcon,
                  height: 18,
                  width: 18,
                  color: isSelected
                      ? Colors.white
                      : JebnahTokens.textPrimary(context),
                ),
                const SizedBox(width: 8),
                Text(
                  tabButtonModel!.buttonText ?? '',
                  style: poppinsSemiBold.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: isSelected
                        ? Colors.white
                        : JebnahTokens.textPrimary(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
