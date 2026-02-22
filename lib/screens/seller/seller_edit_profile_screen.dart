import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../di/application_module.dart';
import '../../services/seller/seller_repository.dart';
import '../../services/seller/model/store_model.dart';
import '../../services/storage/supabase_storage_service.dart';
import '../../controllers/auth/auth_controller.dart';
import '../../styles/app_colors.dart';
import '../../styles/app_sizes.dart';
import '../../styles/text_styles.dart';

class SellerEditProfileScreen extends StatefulWidget {
  const SellerEditProfileScreen({super.key});

  @override
  State<SellerEditProfileScreen> createState() =>
      _SellerEditProfileScreenState();
}

class _SellerEditProfileScreenState extends State<SellerEditProfileScreen> {
  final SellerRepository _sellerRepository = locator();
  final authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _storeNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _descriptionController;

  String? _storeImageUrl;
  File? _selectedImage;
  bool _isLoading = false;
  StoreModel? _store;

  @override
  void initState() {
    super.initState();
    _storeNameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _descriptionController = TextEditingController();
    _loadStoreData();
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadStoreData() async {
    setState(() => _isLoading = true);

    final args = Get.arguments;
    String? storeId;
    if (args is String) {
      storeId = args;
    } else if (args is Map) {
      storeId = args['storeId'] as String?;
    }

    if (storeId != null) {
      final result = await _sellerRepository.getStore(storeId);
      result.fold(
        (error) {
          Get.snackbar('Error', error.message,
              snackPosition: SnackPosition.BOTTOM);
        },
        (store) {
          setState(() {
            _store = store;
            _storeNameController.text = store.storeName;
            _emailController.text = store.email ?? '';
            _phoneController.text = store.phoneNumber ?? '';
            _descriptionController.text = store.description ?? '';
            _storeImageUrl = store.storeImageUrl;
          });
        },
      );
    }

    setState(() => _isLoading = false);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image =
        await picker.pickImage(source: ImageSource.gallery, maxWidth: 512);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_store == null) return;

    setState(() => _isLoading = true);

    try {
      String? imageUrl = _storeImageUrl;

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

      final updates = <String, dynamic>{
        'store_name': _storeNameController.text,
        'phone_number': _phoneController.text,
        'description': _descriptionController.text,
        'updated_at': DateTime.now().toIso8601String(),
      };

      final user = authController.currentUser.value;
      if (user?.phoneVerified == true) {
        updates['email'] = _emailController.text;
      }

      if (imageUrl != null) {
        updates['store_image_url'] = imageUrl;
      }

      final firestore = locator<FirebaseFirestore>();
      final storeId = _store!.id!;
      await firestore.collection('stores').doc(storeId).update(updates);

      Get.snackbar('Berhasil', 'Profil toko berhasil diperbarui',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.colorGreen.withOpacity(0.9),
          colorText: AppColors.colorWhite);
      Get.back(result: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = authController.currentUser.value;
    final canEditEmail = user?.phoneVerified == true;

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
          title: Text('Ubah Profil Toko', style: TextStyles.dark18Semibold),
          centerTitle: true,
        ),
        body: _isLoading && _store == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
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
                                  : (_storeImageUrl != null
                                      ? ClipOval(
                                          child: Image.network(
                                              _storeImageUrl!,
                                              fit: BoxFit.cover,
                                              width: 100,
                                              height: 100),
                                        )
                                      : const Icon(Icons.store,
                                          size: 50,
                                          color: AppColors.colorGrey)),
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
                                        color: AppColors.colorWhite,
                                        width: 2),
                                  ),
                                  child: const Icon(Icons.camera_alt,
                                      size: 16,
                                      color: AppColors.colorWhite),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.s),
                      Center(
                        child: Text(
                          'Foto profil tidak mempengaruhi verifikasi',
                          style: TextStyles.grey12Regular,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      _buildLabel('Nama Toko', required: true),
                      const SizedBox(height: AppSpacing.s),
                      TextFormField(
                        controller: _storeNameController,
                        decoration:
                            _inputDecoration('Masukkan nama toko'),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Nama toko tidak boleh kosong'
                            : null,
                      ),

                      const SizedBox(height: AppSpacing.m),

                      _buildLabel('Email'),
                      const SizedBox(height: AppSpacing.s),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        enabled: canEditEmail,
                        decoration:
                            _inputDecoration('Email toko').copyWith(
                          fillColor: canEditEmail
                              ? AppColors.colorWhite
                              : AppColors.colorBackground,
                          filled: true,
                        ),
                      ),
                      if (!canEditEmail)
                        Padding(
                          padding:
                              const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            'Email hanya bisa diubah jika No. HP sudah terverifikasi',
                            style: TextStyles.grey12Regular.copyWith(
                              color: AppColors.colorOrange,
                            ),
                          ),
                        ),

                      const SizedBox(height: AppSpacing.m),

                      _buildLabel('No. HP', required: true),
                      const SizedBox(height: AppSpacing.s),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration:
                            _inputDecoration('Masukkan no. HP'),
                        validator: (v) => v == null || v.isEmpty
                            ? 'No. HP tidak boleh kosong'
                            : null,
                      ),

                      const SizedBox(height: AppSpacing.m),

                      _buildLabel('Deskripsi Toko'),
                      const SizedBox(height: AppSpacing.s),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: _inputDecoration(
                            'Deskripsi toko (opsional)'),
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.colorPrimary,
                            padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.m),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  AppRadius.medium),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(
                                            AppColors.colorWhite),
                                  ),
                                )
                              : Text('Simpan',
                                  style: TextStyles.white14SemiBold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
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
