import 'package:flutter/material.dart';
import '../../../features/onboarding/domain/models/onboarding_model.dart';

class OnBoardingWidget extends StatelessWidget {
  final OnBoardingModel onBoardingModel;
  const OnBoardingWidget({super.key, required this.onBoardingModel});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Image.asset(
          onBoardingModel.imageUrl,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
