import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../services/storage/supabase_storage_service.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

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
            Get.snackbar('Error', 'Gagal upload foto: ${error.message}',
                snackPosition: SnackPosition.BOTTOM);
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
          Get.snackbar('Berhasil', 'Profil berhasil diperbarui',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.colorGreen.withOpacity(0.9),
              colorText: AppColors.colorWhite);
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
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.colorLightGrey,
                          shape: BoxShape.circle,
                        ),
                        child: _selectedImage != null
                            ? ClipOval(
                                child: Image.file(_selectedImage!,
                                    fit: BoxFit.cover,
                                    width: 100,
                                    height: 100),
                              )
                            : (_profileImageUrl != null
                                ? ClipOval(
                                    child: Image.network(_profileImageUrl!,
                                        fit: BoxFit.cover,
                                        width: 100,
                                        height: 100),
                                  )
                                : const Icon(Icons.person,
                                    size: 50, color: AppColors.colorGrey)),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.colorPrimary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: AppColors.colorWhite, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt,
                                size: 16, color: AppColors.colorWhite),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                _buildLabel('Nama Lengkap'),
                const SizedBox(height: AppSpacing.s),
                TextFormField(
                  controller: _fullNameController,
                  decoration: _inputDecoration('Masukkan nama lengkap'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
                ),

                const SizedBox(height: AppSpacing.m),

                _buildLabel('Email'),
                const SizedBox(height: AppSpacing.s),
                TextFormField(
                  initialValue: user?.email ?? '',
                  enabled: false,
                  decoration: _inputDecoration('Email').copyWith(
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
                  decoration: _inputDecoration('Masukkan no. HP'),
                ),

                const SizedBox(height: AppSpacing.m),

                _buildLabel('Tanggal Lahir'),
                const SizedBox(height: AppSpacing.s),
                InkWell(
                  onTap: _selectBirthDate,
                  child: InputDecorator(
                    decoration: _inputDecoration('Pilih tanggal lahir').copyWith(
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

                const SizedBox(height: AppSpacing.xl),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.colorPrimary,
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.m),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppRadius.medium),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.colorWhite),
                            ),
                          )
                        : Text('Simpan', style: TextStyles.white14SemiBold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(text, style: TextStyles.dark14Semibold);
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyles.lightGrey14Regular,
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
        borderSide: const BorderSide(color: AppColors.colorLightGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: const BorderSide(color: AppColors.colorPrimary),
      ),
    );
  }
}
