import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../common/models/config_model.dart';
import '../../../common/widgets/jebnah_icon.dart';
import '../../../features/address/domain/models/address_model.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/order/enums/delivery_charge_type.dart';
import '../../../features/order/providers/order_provider.dart';
import '../../../features/splash/providers/splash_provider.dart';
import '../../../helper/checkout_helper.dart';
import '../../../helper/custom_snackbar_helper.dart';
import '../../../helper/route_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class AddressWidget extends StatelessWidget {
  final AddressModel addressModel;
  final int index;
  final bool fromSelectAddress;
  final bool? isAvailableForDelivery;

  const AddressWidget({
    super.key,
    required this.addressModel,
    required this.index,
    this.fromSelectAddress = false,
    this.isAvailableForDelivery,
  });

  @override
  Widget build(BuildContext context) {
    final LocationProvider locationProvider = Provider.of<LocationProvider>(
      context,
      listen: false,
    );
    final OrderProvider orderProvider = Provider.of<OrderProvider>(
      context,
      listen: false,
    );
    final ConfigModel configModel = Provider.of<SplashProvider>(
      context,
      listen: false,
    ).configModel!;

    final bool isSelected =
        fromSelectAddress && index == locationProvider.selectAddressIndex;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        if (fromSelectAddress && (isAvailableForDelivery ?? false)) {
          if ((configModel.googleMapStatus ?? false) &&
              CheckOutHelper.getDeliveryChargeType() ==
                  DeliveryChargeType.distance.name) {
            bool isAvailable = CheckOutHelper.isBranchAvailable(
              branches: configModel.branches ?? [],
              selectedBranch:
                  configModel.branches![orderProvider.branchIndex],
              selectedAddress: locationProvider.addressList![index],
            );

            CheckOutHelper.selectDeliveryAddress(
              isAvailable: isAvailable,
              index: index,
              configModel: configModel,
              locationProvider: locationProvider,
              orderProvider: orderProvider,
              fromAddressList: true,
            );
          } else {
            CheckOutHelper.selectDeliveryAddress(
              isAvailable: true,
              index: index,
              configModel: configModel,
              locationProvider: locationProvider,
              orderProvider: orderProvider,
              fromAddressList: true,
            );
          }

          final isDialogOpen =
              ModalRoute.of(context).runtimeType == DialogRoute;
          if (isDialogOpen) {
            Navigator.pop(context);
          }
        }
      },
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isSelected
                  ? JebnahTokens.greenTint(context)
                  : JebnahTokens.card(context),
              border: Border.all(
                width: isSelected ? 1.5 : 1,
                color: isSelected
                    ? JebnahTokens.green
                    : JebnahTokens.border(context),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                if (fromSelectAddress)
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? JebnahTokens.green
                        : JebnahTokens.textMuted(context),
                    size: 22,
                  )
                else
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: JebnahTokens.greenTint(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: JebnahIcon(
                        JebnahIcons.locationLine,
                        size: 20,
                        color: JebnahTokens.green,
                      ),
                    ),
                  ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        getTranslated(addressModel.addressType ?? 'other', context),
                        style: poppinsBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: JebnahTokens.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        addressModel.address ?? '',
                        maxLines: fromSelectAddress ? 1 : 3,
                        overflow: TextOverflow.ellipsis,
                        style: poppinsRegular.copyWith(
                          color: JebnahTokens.textMuted(context),
                          fontSize: Dimensions.fontSizeSmall,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                if (!fromSelectAddress)
                  PopupMenuButton<String>(
                    color: JebnahTokens.card(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: JebnahTokens.border(context)),
                    ),
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: JebnahTokens.textMuted(context),
                      size: 20,
                    ),
                    onSelected: (String result) {
                      if (result == 'delete') {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                JebnahTokens.green,
                              ),
                            ),
                          ),
                        );

                        Provider.of<LocationProvider>(
                          context,
                          listen: false,
                        ).deleteUserAddressByID(addressModel.id, index, (
                          bool isSuccessful,
                          String message,
                        ) {
                          Navigator.pop(context);
                          showCustomSnackBarHelper(
                            message,
                            isError: isSuccessful,
                          );
                        });
                      } else {
                        Provider.of<LocationProvider>(
                          context,
                          listen: false,
                        ).updateAddressStatusMessage(message: '');

                        RouteHelper.getUpdateAddressRoute(addressModel);
                      }
                    },
                    itemBuilder: (BuildContext c) => <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Text(
                          getTranslated('edit', context),
                          style: poppinsMedium.copyWith(
                            color: JebnahTokens.textPrimary(context),
                          ),
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(
                          getTranslated('delete', context),
                          style: poppinsMedium.copyWith(
                            color: JebnahTokens.rose,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          if (fromSelectAddress && !(isAvailableForDelivery ?? false))
            Positioned.fill(
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: JebnahTokens.navyDark.withValues(alpha: 0.68),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    getTranslated('out_of_coverage_for_this_branch', context),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: poppinsSemiBold.copyWith(
                      color: Colors.white,
                      fontSize: Dimensions.fontSizeSmall,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
