import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../features/address/domain/models/address_model.dart';
import '../../../features/address/providers/location_provider.dart';
import '../../../features/auth/widgets/country_code_picker_widget.dart';
import '../../../helper/responsive_helper.dart';
import '../../../localization/language_constraints.dart';
import '../../../theme/jebnah_design_tokens.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';

class AddressDetailsWidget extends StatelessWidget {
  final TextEditingController contactPersonNameController;
  final TextEditingController contactPersonNumberController;
  final TextEditingController streetNumberController;
  final TextEditingController houseNumberController;
  final TextEditingController florNumberController;
  final TextEditingController cityController;
  final TextEditingController districtController;
  final TextEditingController streetNameController;

  final FocusNode nameNode;
  final FocusNode numberNode;
  final FocusNode addressNode;
  final FocusNode stateNode;
  final FocusNode houseNode;
  final FocusNode florNode;
  final FocusNode cityNode;
  final FocusNode districtNode;
  final FocusNode streetNameNode;

  final bool isEnableUpdate;
  final bool fromCheckout;
  final AddressModel? address;
  final String countryCode;
  final Function(String) onValueChange;

  const AddressDetailsWidget({
    super.key,
    required this.contactPersonNameController,
    required this.contactPersonNumberController,
    required this.streetNumberController,
    required this.houseNumberController,
    required this.florNumberController,
    required this.cityController,
    required this.districtController,
    required this.streetNameController,
    required this.nameNode,
    required this.numberNode,
    required this.addressNode,
    required this.stateNode,
    required this.houseNode,
    required this.florNode,
    required this.cityNode,
    required this.districtNode,
    required this.streetNameNode,
    required this.isEnableUpdate,
    required this.fromCheckout,
    this.address,
    required this.countryCode,
    required this.onValueChange,
  });

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: label,
      labelText: label,
      hintStyle: poppinsRegular.copyWith(
        fontSize: Dimensions.fontSizeSmall,
        color: JebnahTokens.textMuted(context),
      ),
      labelStyle: poppinsMedium.copyWith(
        fontSize: Dimensions.fontSizeSmall,
        color: JebnahTokens.textMuted(context),
      ),
      prefixIcon: Icon(
        icon,
        size: 20,
        color: JebnahTokens.textMuted(context),
      ),
      filled: true,
      fillColor: JebnahTokens.surfaceMuted(context),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: JebnahTokens.border(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: JebnahTokens.border(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: JebnahTokens.green, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Consumer<LocationProvider>(
      builder: (context, locationProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Address Label Type Pills (Home / Workplace / Other)
            if (locationProvider.getAllAddressType.isNotEmpty) ...[
              Text(
                getTranslated('label_as', context),
                style: poppinsBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: JebnahTokens.textPrimary(context),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: locationProvider.getAllAddressType.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final bool isSelected =
                        locationProvider.selectAddressIndex == i;
                    final Color selectedBg = JebnahTokens.isDark(context)
                        ? JebnahTokens.green
                        : JebnahTokens.navyDark;
                    return InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () =>
                          locationProvider.updateAddressIndex(i, true),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? selectedBg
                              : JebnahTokens.surfaceMuted(context),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected
                                ? selectedBg
                                : JebnahTokens.border(context),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            getTranslated(
                              locationProvider.getAllAddressType[i],
                              context,
                            ),
                            style: poppinsSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: isSelected
                                  ? Colors.white
                                  : JebnahTokens.textPrimary(context),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
            ],

            // Contact Person Name
            TextFormField(
              controller: contactPersonNameController,
              focusNode: nameNode,
              style: poppinsRegular.copyWith(
                color: JebnahTokens.textPrimary(context),
              ),
              decoration: _inputDecoration(
                context,
                label: getTranslated('contact_person_name', context),
                icon: Icons.person_outline_rounded,
              ),
            ),
            const SizedBox(height: 14),

            // Phone Number with Country Picker
            Row(
              children: [
                Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: JebnahTokens.surfaceMuted(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: JebnahTokens.border(context)),
                  ),
                  child: CountryCodePickerWidget(
                    initialSelection: countryCode,
                    onChanged: (code) {
                      onValueChange(code.code!);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: contactPersonNumberController,
                    focusNode: numberNode,
                    keyboardType: TextInputType.phone,
                    style: poppinsRegular.copyWith(
                      color: JebnahTokens.textPrimary(context),
                    ),
                    decoration: _inputDecoration(
                      context,
                      label: getTranslated('phone_number', context),
                      icon: Icons.phone_outlined,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // City
            TextFormField(
              controller: cityController,
              focusNode: cityNode,
              style: poppinsRegular.copyWith(
                color: JebnahTokens.textPrimary(context),
              ),
              decoration: _inputDecoration(
                context,
                label: getTranslated('city', context),
                icon: Icons.location_city_outlined,
              ),
            ),
            const SizedBox(height: 14),

            // District
            TextFormField(
              controller: districtController,
              focusNode: districtNode,
              style: poppinsRegular.copyWith(
                color: JebnahTokens.textPrimary(context),
              ),
              decoration: _inputDecoration(
                context,
                label: getTranslated('district', context),
                icon: Icons.location_on_outlined,
              ),
            ),
            const SizedBox(height: 14),

            // Street Name
            TextFormField(
              controller: streetNameController,
              focusNode: streetNameNode,
              style: poppinsRegular.copyWith(
                color: JebnahTokens.textPrimary(context),
              ),
              decoration: _inputDecoration(
                context,
                label: getTranslated('street_name', context),
                icon: Icons.signpost_outlined,
              ),
            ),
            const SizedBox(height: 14),

            // Street Number / House / Floor
            if (isDesktop)
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: streetNumberController,
                      focusNode: stateNode,
                      style: poppinsRegular.copyWith(
                        color: JebnahTokens.textPrimary(context),
                      ),
                      decoration: _inputDecoration(
                        context,
                        label: getTranslated('street_number', context),
                        icon: Icons.tag_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: houseNumberController,
                      focusNode: houseNode,
                      style: poppinsRegular.copyWith(
                        color: JebnahTokens.textPrimary(context),
                      ),
                      decoration: _inputDecoration(
                        context,
                        label: getTranslated('house_number', context),
                        icon: Icons.home_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: florNumberController,
                      focusNode: florNode,
                      style: poppinsRegular.copyWith(
                        color: JebnahTokens.textPrimary(context),
                      ),
                      decoration: _inputDecoration(
                        context,
                        label: getTranslated('floor_number', context),
                        icon: Icons.layers_outlined,
                      ),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  TextFormField(
                    controller: streetNumberController,
                    focusNode: stateNode,
                    style: poppinsRegular.copyWith(
                      color: JebnahTokens.textPrimary(context),
                    ),
                    decoration: _inputDecoration(
                      context,
                      label: getTranslated('street_number', context),
                      icon: Icons.tag_rounded,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: houseNumberController,
                          focusNode: houseNode,
                          style: poppinsRegular.copyWith(
                            color: JebnahTokens.textPrimary(context),
                          ),
                          decoration: _inputDecoration(
                            context,
                            label: getTranslated('house_number', context),
                            icon: Icons.home_outlined,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: florNumberController,
                          focusNode: florNode,
                          style: poppinsRegular.copyWith(
                            color: JebnahTokens.textPrimary(context),
                          ),
                          decoration: _inputDecoration(
                            context,
                            label: getTranslated('floor_number', context),
                            icon: Icons.layers_outlined,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
