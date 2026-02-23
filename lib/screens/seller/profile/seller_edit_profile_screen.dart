import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:second_story/di/application_module.dart';
import 'package:second_story/services/seller/profile/seller_repository.dart';
import 'package:second_story/services/seller/profile/model/store_model.dart';
import 'package:second_story/services/shared/storage/supabase_storage_service.dart';
import 'package:second_story/controllers/shared/auth/auth_controller.dart';
import 'package:second_story/styles/app_colors.dart';
import 'package:second_story/styles/app_sizes.dart';
import 'package:second_story/styles/text_styles.dart';
import 'package:second_story/components/avatar/editable_avatar.dart';
import 'widgets/seller_edit_profile_form_helpers.dart';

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
                      EditableAvatar(
                        selectedImage: _selectedImage,
                        imageUrl: _storeImageUrl,
                        onPickImage: _pickImage,
                        placeholderIcon: Icons.store,
                        helperText: 'Foto profil tidak mempengaruhi verifikasi',
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      buildEditProfileLabel('Nama Toko', required: true),
                      const SizedBox(height: AppSpacing.s),
                      TextFormField(
                        controller: _storeNameController,
                        decoration:
                            editProfileInputDecoration('Masukkan nama toko'),
                        validator: (v) => v == null || v.isEmpty
                            ? 'Nama toko tidak boleh kosong'
                            : null,
                      ),

                      const SizedBox(height: AppSpacing.m),

                      buildEditProfileLabel('Email'),
                      const SizedBox(height: AppSpacing.s),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        enabled: canEditEmail,
                        decoration:
                            editProfileInputDecoration('Email toko').copyWith(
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

                      buildEditProfileLabel('No. HP', required: true),
                      const SizedBox(height: AppSpacing.s),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration:
                            editProfileInputDecoration('Masukkan no. HP'),
                        validator: (v) => v == null || v.isEmpty
                            ? 'No. HP tidak boleh kosong'
                            : null,
                      ),

                      const SizedBox(height: AppSpacing.m),

                      buildEditProfileLabel('Deskripsi Toko'),
                      const SizedBox(height: AppSpacing.s),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: editProfileInputDecoration(
                            'Deskripsi toko (opsional)'),
                      ),

                    ],
                  ),
                ),
              ),
        bottomNavigationBar: SellerEditProfileBottomBar(
          isLoading: _isLoading,
          onSave: _saveProfile,
        ),
      ),
    );
  }
}
