import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:second_story/controllers/buyer/checkout/checkout_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'widgets/checkout_address_section.dart';
import 'widgets/checkout_bottom_bar.dart';
import 'widgets/checkout_message_section.dart';
import 'widgets/checkout_payment_method_section.dart';
import 'widgets/checkout_payment_summary_section.dart';
import 'widgets/checkout_product_section.dart';
import 'widgets/checkout_shipping_section.dart';
import 'widgets/checkout_voucher_section.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CheckoutController());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorTransparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorBackground,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Checkout', style: TextStyles.dark18Semibold),
          centerTitle: false,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage.value.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Text(
                  controller.errorMessage.value,
                  style: TextStyles.dark16Regular,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CheckoutAddressSection(controller: controller),
                    const SizedBox(height: AppSpacing.s),
                    CheckoutProductSection(controller: controller),
                    const SizedBox(height: AppSpacing.s),
                    CheckoutMessageSection(controller: controller),
                    const SizedBox(height: AppSpacing.s),
                    CheckoutShippingSection(controller: controller),
                    const SizedBox(height: AppSpacing.s),
                    const CheckoutPaymentMethodSection(),
                    const SizedBox(height: AppSpacing.s),
                    CheckoutVoucherSection(controller: controller),
                    const SizedBox(height: AppSpacing.s),
                    CheckoutPaymentSummarySection(controller: controller),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
              CheckoutBottomBar(controller: controller),
            ],
          );
        }),
      ),
    );
  }
}
