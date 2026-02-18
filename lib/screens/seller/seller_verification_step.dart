import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/seller/seller_verification_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class SellerVerificationStep extends StatelessWidget {
  const SellerVerificationStep({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerVerificationController>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          _buildSectionLabel('Nama Lengkap', required: true),
          const SizedBox(height: 10),
          Obx(() => TextField(
            onChanged: controller.updateFullName,
            decoration: InputDecoration(
              hintText: 'Masukkan Nama Lengkap',
              hintStyle: TextStyles.lightGrey14Regular,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorLightGrey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorLightGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorPrimary),
              ),
              suffixText: '${controller.fullName.value.length}/40',
              suffixStyle: TextStyles.grey12Regular,
            ),
            maxLength: 40,
            buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
          )),

          const SizedBox(height: 10),


          _buildSectionLabel('Tanggal Lahir', required: true),
          const SizedBox(height: 10),
          Obx(() => InkWell(
            onTap: () => _selectBirthDate(controller, context),
            child: InputDecorator(
              decoration: InputDecoration(
                hintText: 'Pilih Tanggal Lahir',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(color: AppColors.colorLightGrey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(color: AppColors.colorLightGrey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  borderSide: const BorderSide(color: AppColors.colorPrimary),
                ),
                suffixIcon: const Icon(Icons.calendar_today, color: AppColors.colorGrey),
              ),
              child: Text(
                controller.birthDate.value.isEmpty
                    ? 'Pilih Tanggal Lahir'
                    : controller.birthDate.value,
                style: controller.birthDate.value.isEmpty
                    ? TextStyles.lightGrey14Regular
                    : TextStyles.dark14Regular,
              ),
            ),
          )),

          const SizedBox(height: 10),

          _buildSectionLabel('Email', required: true),
          const SizedBox(height: 10),
          Obx(() => TextField(
            controller: TextEditingController(text: controller.email.value),
            onChanged: controller.updateEmail,
            enabled: controller.canEditEmail.value,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'Masukkan Email',
              hintStyle: TextStyles.lightGrey14Regular,
              filled: !controller.canEditEmail.value,
              fillColor: !controller.canEditEmail.value 
                  ? AppColors.colorLightGrey.withOpacity(0.3) 
                  : AppColors.colorWhite,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorLightGrey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorLightGrey),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: BorderSide(color: AppColors.colorLightGrey.withOpacity(0.5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorPrimary),
              ),
              suffixIcon: !controller.canEditEmail.value
                  ? const Icon(Icons.lock, color: AppColors.colorGrey, size: 18)
                  : null,
            ),
          )),
          Obx(() {
            if (!controller.canEditEmail.value) {
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Email hanya bisa diubah setelah No. HP terverifikasi',
                  style: TextStyles.grey12Regular.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          const SizedBox(height: 10),

          _buildSectionLabel('No. HP', required: true),
          const SizedBox(height: 10),
          Obx(() => TextField(
            controller: TextEditingController(text: controller.phoneNumber.value),
            onChanged: controller.updatePhoneNumber,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: 'Masukkan No. HP',
              hintStyle: TextStyles.lightGrey14Regular,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorLightGrey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorLightGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: const BorderSide(color: AppColors.colorPrimary),
              ),
              suffixIcon: controller.isPhoneVerified.value
                  ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
                  : null,
            ),
          )),
          Obx(() {
            if (controller.isPhoneVerified.value) {
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'No. HP telah terverifikasi',
                      style: TextStyles.grey12Regular.copyWith(
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          const SizedBox(height: 10),

          Obx(() => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.scale(
                scale: 0.9,
                child: Checkbox(
                  value: controller.agreedToTerms.value,
                  onChanged: controller.toggleTermsAgreement,
                  activeColor: AppColors.colorPrimary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s),
                  child: RichText(
                    text: TextSpan(
                      text: 'Saya Menyetujui ',
                      style: TextStyles.dark12Regular,
                      children: [
                        TextSpan(
                          text: 'Syarat & Ketentuan.',
                          style: TextStyles.primary12Regular.copyWith(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )),

          const SizedBox(height: AppSpacing.m),


          Container(
            padding: const EdgeInsets.all(AppSpacing.m),
            decoration: BoxDecoration(
              color: AppColors.colorBackground,
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Text(
              'Dengan melengkapi formulir ini, Penjual telah menyatakan bahwa:\n\n'
              '• Semua info yang diberikan kepada SecondStory adalah akurat, valid, dan terbaru.\n\n'
              '• Penjual memiliki izin dan kekuasaan penuh sesuai hukum yang berlaku untuk menawarkan semua produk di SecondStory.\n\n'
              '• Semua tindakan yang dilakukan oleh Penjual telah sah, serta merupakan perjanjian yang berlaku bagi Penjual.',
              style: TextStyles.grey10Regular,
            ),
          ),

          const SizedBox(height: AppSpacing.m),


          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return Container(
                padding: const EdgeInsets.all(AppSpacing.m),
                decoration: BoxDecoration(
                  color: AppColors.colorRedShade50,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(color: AppColors.colorRedShade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppColors.colorRedShade700, size: 20),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Text(
                        controller.errorMessage.value,
                        style: TextStyles.dark12Regular.copyWith(
                          color: AppColors.colorRedShade700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyles.dark14Semibold,
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyles.dark14Semibold.copyWith(
                color: AppColors.colorRed,
              ),
            ),
        ],
      ),
    );
  }

  void _selectBirthDate(SellerVerificationController controller, BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.colorPrimary,
              onPrimary: AppColors.colorWhite,
              onSurface: AppColors.colorDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      controller.updateBirthDate(picked);
    }
  }
}
