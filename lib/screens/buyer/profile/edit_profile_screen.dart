import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/services/shared/storage/supabase_storage_service.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/components/button/custom_primary_button.dart';
import 'package:second_story/components/avatar/editable_avatar.dart';
import 'widgets/edit_profile_input_decoration.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _birthDateController;
  String? _profileImageUrl;
  bool _isLoading = false;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    final user = authController.currentUser.value;
    _fullNameController =
        TextEditingController(text: user?.fullName ?? user?.username ?? '');
    _phoneController =
        TextEditingController(text: user?.phoneNumber ?? '');
    _birthDateController =
        TextEditingController(text: user?.birthDate ?? '');
    _profileImageUrl = user?.profileImageUrl;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _selectBirthDate() async {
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
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      final year = picked.year.toString();
      setState(() {
        _birthDateController.text = '$day/$month/$year';
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? imageUrl = _profileImageUrl;

      if (_selectedImage != null) {
        final storageService = SupabaseStorageService();
        final xFile = XFile(_selectedImage!.path);
        final result = await storageService.uploadProductImage(xFile);
        result.fold(
          (error) {
          },
          (url) {
            imageUrl = url;
          },
        );
      }

      final fields = <String, dynamic>{};
      if (_fullNameController.text.isNotEmpty) {
        fields['fullName'] = _fullNameController.text;
      }
      if (_phoneController.text.isNotEmpty) {
        fields['phoneNumber'] = _phoneController.text;
      }
      if (_birthDateController.text.isNotEmpty) {
        fields['birthDate'] = _birthDateController.text;
      }
      if (imageUrl != null) {
        fields['profileImageUrl'] = imageUrl;
      }

      if (fields.isNotEmpty) {
        final success = await authController.updateUserFields(fields);
        if (success) {
          Get.back(result: true);
        }
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = authController.currentUser.value;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.colorWhite,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.colorWhite,
        appBar: AppBar(
          backgroundColor: AppColors.colorWhite,
          surfaceTintColor: AppColors.colorWhite,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.colorPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text('Ubah Profil', style: TextStyles.dark18Semibold),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EditableAvatar(
                  selectedImage: _selectedImage,
                  imageUrl: _profileImageUrl,
                  onPickImage: _pickImage,
                  placeholderIcon: Icons.person,
                ),

                const SizedBox(height: AppSpacing.xl),

                _buildLabel('Nama Lengkap'),
                const SizedBox(height: AppSpacing.s),
                TextFormField(
                  controller: _fullNameController,
                  decoration: editProfileInputDecoration('Masukkan nama lengkap'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
                ),

                const SizedBox(height: AppSpacing.m),

                _buildLabel('Email'),
                const SizedBox(height: AppSpacing.s),
                TextFormField(
                  initialValue: user?.email ?? '',
                  enabled: false,
                  decoration: editProfileInputDecoration('Email').copyWith(
                    fillColor: AppColors.colorBackground,
                    filled: true,
                    suffixIcon: user?.emailVerified == true
                        ? const Icon(Icons.check_circle,
                            color: AppColors.colorGreen, size: 20)
                        : const Icon(Icons.warning,
                            color: AppColors.colorOrange, size: 20),
                  ),
                ),

                const SizedBox(height: AppSpacing.m),

                _buildLabel('No. HP'),
                const SizedBox(height: AppSpacing.s),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: editProfileInputDecoration('Masukkan no. HP'),
                ),

                const SizedBox(height: AppSpacing.m),

                _buildLabel('Tanggal Lahir'),
                const SizedBox(height: AppSpacing.s),
                InkWell(
                  onTap: _selectBirthDate,
                  child: InputDecorator(
                    decoration: editProfileInputDecoration('Pilih tanggal lahir').copyWith(
                      suffixIcon: const Icon(Icons.calendar_today,
                          color: AppColors.colorGrey, size: 20),
                    ),
                    child: Text(
                      _birthDateController.text.isEmpty
                          ? 'Pilih tanggal lahir'
                          : _birthDateController.text,
                      style: _birthDateController.text.isEmpty
                          ? TextStyles.lightGrey14Regular
                          : TextStyles.dark14Regular,
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.colorWhite,
            boxShadow: [
              BoxShadow(
                color: AppColors.colorBlack.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: CustomButtonPrimary(
                text: 'Simpan',
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _saveProfile,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: TextStyles.dark14Semibold);
  }
}
