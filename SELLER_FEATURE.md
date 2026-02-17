# Fitur Seller Onboarding

Dokumentasi lengkap untuk fitur seller onboarding yang terinspirasi dari Shopee.

## 📋 Daftar Isi

1. [Overview](#overview)
2. [Arsitektur](#arsitektur)
3. [Struktur File](#struktur-file)
4. [Flow Onboarding](#flow-onboarding)
5. [Cara Akses Fitur](#cara-akses-fitur)
6. [Data Models](#data-models)
7. [Dummy Data](#dummy-data)
8. [Integrasi Firebase (Future)](#integrasi-firebase-future)

---

## Overview

Fitur ini memungkinkan user untuk beralih dari akun buyer menjadi seller dengan membuka toko mereka sendiri. Proses onboarding dibagi menjadi 3 langkah:

1. **Verifikasi Identitas**: Upload KTP, input NIK, pilih jenis usaha
2. **Informasi Toko**: Nama toko, deskripsi, alamat, logo
3. **Upload Produk Pertama**: Tambahkan produk awal untuk toko

Setelah onboarding selesai, seller dapat mengakses dashboard dengan fitur:
- Statistik toko (total produk, penjualan hari ini, total penjualan)
- Manajemen pesanan
- Manajemen produk
- Pengaturan pengiriman
- Performa toko
- Profil toko

---

## Arsitektur

Mengikuti pola **MVVM** yang sudah ada di project ini:

```
View (Screen) 
    ↓ 
Controller (GetX)
    ↓
Repository
    ↓
DataSource (Dummy/Firebase)
```

### Layer Details

**1. Data Layer** (`lib/services/seller/`)
- `model/` - Data models dengan serialization
- `seller_data_source.dart` - Dummy data source dengan in-memory caching
- `seller_repository.dart` - Repository layer untuk abstraksi data

**2. Business Logic Layer** (`lib/controllers/seller/`)
- Controllers menggunakan GetX untuk state management
- Form validation dan business rules
- Error handling dengan Either monad (dartz)

**3. Presentation Layer** (`lib/screens/seller/`)
- Flutter widgets dengan Material Design
- Responsive layouts
- Loading states dan error displays

**4. Dependency Injection** (`lib/di/`)
- GetIt untuk DI container
- Lazy singleton registration
- Module-based organization

---

## Struktur File

```
lib/
├── services/seller/
│   ├── model/
│   │   ├── seller_verification_model.dart      # Model verifikasi seller
│   │   ├── store_model.dart                     # Model data toko
│   │   ├── store_shipping_setting_model.dart    # Model pengaturan pengiriman
│   │   └── add_product_model.dart               # Model produk
│   ├── seller_data_source.dart                  # Dummy data source
│   └── seller_repository.dart                   # Repository layer
│
├── controllers/seller/
│   ├── seller_verification_controller.dart      # Controller step 1
│   ├── store_info_controller.dart               # Controller step 2
│   ├── add_product_controller.dart              # Controller step 3
│   ├── seller_onboarding_controller.dart        # Main orchestrator
│   ├── seller_dashboard_controller.dart         # Dashboard controller
│   └── shipping_settings_controller.dart        # Shipping settings controller
│
└── screens/seller/
    ├── seller_onboarding_screen.dart            # Main onboarding dengan stepper
    ├── seller_verification_step.dart            # Step 1 UI
    ├── store_info_step.dart                     # Step 2 UI
    ├── upload_product_step.dart                 # Step 3 UI
    ├── seller_dashboard_screen.dart             # Dashboard seller
    └── shipping_settings_screen.dart            # Pengaturan pengiriman
```

---

## Flow Onboarding

### 1. Entry Point

User membuka **Profil** → Tap menu "Toko Saya" → 
- Jika belum punya toko: Navigasi ke `/seller/onboarding`
- Jika sudah punya toko: Navigasi ke `/seller/dashboard`

### 2. Step-by-Step Process

#### Step 1: Verifikasi Identitas
**Screen**: `seller_verification_step.dart`  
**Controller**: `SellerVerificationController`

- User pilih jenis usaha (Perorangan/Badan Usaha)
- Upload foto KTP (dari galeri atau kamera)
- Input nama lengkap sesuai KTP
- Input NIK (16 digit)
- Centang checkbox setuju syarat & ketentuan
- Validasi form sebelum next:
  - KTP harus ter-upload
  - Nama tidak boleh kosong
  - NIK minimal 16 karakter
  - Checkbox harus dicentang

#### Step 2: Informasi Toko
**Screen**: `store_info_step.dart`  
**Controller**: `StoreInfoController`

- Input nama toko (max 50 karakter)
- Input deskripsi toko
- Pilih alamat toko dari daftar alamat user
- Upload logo toko (opsional)
- Validasi:
  - Nama toko wajib diisi
  - Deskripsi wajib diisi
  - Alamat toko harus dipilih

#### Step 3: Upload Produk Pertama
**Screen**: `upload_product_step.dart`  
**Controller**: `AddProductController`

- Input nama produk
- Input deskripsi produk
- Input harga (format rupiah otomatis)
- Input stok
- Pilih kategori produk
- Upload foto produk (minimal 1, maksimal 10)
- Validasi:
  - Semua field wajib diisi
  - Harga > 0
  - Stok > 0
  - Minimal 1 foto produk

#### Step 4: Selesai
- Submit semua data
- Tampilkan dialog sukses
- Navigasi ke `/seller/dashboard`

### 3. Seller Dashboard

**Screen**: `seller_dashboard_screen.dart`  
**Controller**: `SellerDashboardController`

**Fitur Dashboard:**

1. **Store Stats Card**
   - Jumlah produk
   - Penjualan hari ini
   - Total penjualan
   - Rating toko dengan badge (Unverified/Verified/Trusted)

2. **Menu Grid** (6 items)
   - Kelola Pesanan (Manage Orders)
   - Kelola Produk (Manage Products)
   - Pengaturan Pengiriman (Shipping Settings) → `/seller/shipping-settings`
   - Performa Toko (Store Performance)
   - Profil Toko (Store Profile)
   - Pengaturan (Settings)

---

## Cara Akses Fitur

### Untuk Development/Testing:

1. **Dari Profil Screen**  
   Buka app → Tab Profile → Scroll ke menu "Toko Saya" → Tap

2. **Direct Navigation (untuk testing)**  
   ```dart
   // Dari mana saja di app
   Get.toNamed('/seller/onboarding');
   
   // Atau ke dashboard langsung
   Get.toNamed('/seller/dashboard');
   
   // Atau ke shipping settings
   Get.toNamed('/seller/shipping-settings');
   ```

3. **Routes Configuration**  
   Routes sudah terdaftar di `lib/routes/app_routes.dart`:
   ```dart
   '/seller/onboarding'         → SellerOnboardingScreen
   '/seller/dashboard'          → SellerDashboardScreen
   '/seller/shipping-settings'  → ShippingSettingsScreen
   ```

---

## Data Models

### 1. SellerVerificationModel

```dart
{
  "id": "unique_id",
  "userId": "user_id",
  "businessType": "perorangan|badan_usaha",
  "ktpImageUrl": "https://...",
  "fullName": "Nama Lengkap",
  "nik": "1234567890123456",
  "agreedToTerms": true,
  "verificationStatus": "pending|approved|rejected",
  "submittedAt": "2024-01-01T00:00:00.000Z",
  "verifiedAt": null
}
```

### 2. StoreModel

```dart
{
  "id": "store_id",
  "sellerId": "user_id",
  "storeName": "Nama Toko",
  "storeDescription": "Deskripsi toko",
  "logoUrl": "https://...",
  "address": "Alamat lengkap toko",
  "city": "KOTA MALANG",
  "province": "JAWA TIMUR",
  "postalCode": "65141",
  "phoneNumber": "081234567890",
  "emailVerified": true,
  "phoneVerified": true,
  "badgeLevel": "unverified|verified|trusted",
  "rating": 4.8,
  "totalProducts": 150,
  "totalSales": 5420,
  "todaySales": 12,
  "productListingQuota": 1000,
  "createdAt": "2024-01-01T00:00:00.000Z",
  "updatedAt": "2024-01-01T00:00:00.000Z"
}
```

### 3. StoreShippingSettingModel

```dart
{
  "id": "setting_id",
  "storeId": "store_id",
  "serviceName": "JNE",
  "serviceType": "REG|YES|OKE",
  "isEnabled": true,
  "iconUrl": "https://..."
}
```

### 4. AddProductModel

```dart
{
  "id": "product_id",
  "storeId": "store_id",
  "productName": "Nama Produk",
  "description": "Deskripsi produk",
  "price": 150000,
  "stock": 50,
  "category": "Elektronik",
  "images": ["url1", "url2"],
  "createdAt": "2024-01-01T00:00:00.000Z"
}
```

---

## Dummy Data

Saat ini semua data menggunakan **dummy data** yang disimpan di memory (in-memory caching) di `SellerDataSource`.

### Available Shipping Services (11 services)

Default tersedia 11 ekspedisi dengan berbagai tipe layanan:
- **JNE**: REG, YES, OKE
- **JNT**: REG, CARGO
- **SiCepat**: REG, BEST
- **Anteraja**: REG
- **ID Express**: REG
- **SAP Express**: REG
- **Ninja Express**: STD

Semua services memiliki icon URL placeholder: `https://via.placeholder.com/40x40`

### Data Storage

```dart
Map<String, SellerVerificationModel> _verifications = {};
Map<String, StoreModel> _stores = {};
Map<String, List<StoreShippingSettingModel>> _shippingSettings = {};
Map<String, List<AddProductModel>> _products = {};
```

### Simulated Delays

Semua operasi memiliki delay untuk mensimulasikan API call:
- Submit verification: 1000ms
- Create store: 1500ms
- Add product: 1000ms
- Upload image: 2000ms
- Get data: 800ms

---

## Integrasi Firebase (Future)

### Persiapan untuk Migrasi

Struktur code sudah di-design agar mudah beralih ke Firebase tanpa banyak perubahan:

#### 1. Ganti Data Source

**Sekarang:**
```dart
// lib/di/data_source_module.dart
locator.registerLazySingleton<SellerDataSource>(
  () => SellerDataSource(),
);
```

**Nanti dengan Firebase:**
```dart
locator.registerLazySingleton<SellerDataSource>(
  () => SellerFirebaseDataSource(), // Implement interface yang sama
);
```

#### 2. Firebase Collections Structure

```
/seller_verifications/{userId}
  - id
  - userId
  - businessType
  - ktpImageUrl
  - fullName
  - nik
  - agreedToTerms
  - verificationStatus
  - submittedAt
  - verifiedAt

/stores/{storeId}
  - id
  - sellerId
  - storeName
  - storeDescription
  - logoUrl
  - address, city, province, postalCode
  - phoneNumber
  - emailVerified, phoneVerified
  - badgeLevel
  - rating
  - totalProducts, totalSales, todaySales
  - productListingQuota
  - createdAt, updatedAt

/store_shipping_settings/{storeId}/services/{serviceId}
  - id
  - storeId
  - serviceName
  - serviceType
  - isEnabled
  - iconUrl

/products/{productId}
  - id
  - storeId
  - productName
  - description
  - price
  - stock
  - category
  - images[]
  - createdAt
```

#### 3. Image Upload

**Current**: Return dummy URL  
**Firebase**: 
```dart
// Use Firebase Storage
final ref = FirebaseStorage.instance
    .ref()
    .child('seller_images/${userId}/${imageType}/${timestamp}.jpg');
    
final uploadTask = ref.putFile(File(imagePath));
final snapshot = await uploadTask;
final downloadUrl = await snapshot.ref.getDownloadURL();
```

#### 4. Query Examples

```dart
// Get store by seller ID
final store = await FirebaseFirestore.instance
    .collection('stores')
    .where('sellerId', isEqualTo: userId)
    .limit(1)
    .get();

// Get shipping settings
final settings = await FirebaseFirestore.instance
    .collection('store_shipping_settings')
    .doc(storeId)
    .collection('services')
    .where('isEnabled', isEqualTo: true)
    .get();

// Get products by store
final products = await FirebaseFirestore.instance
    .collection('products')
    .where('storeId', isEqualTo: storeId)
    .orderBy('createdAt', descending: true)
    .get();
```

### Yang TIDAK Perlu Diubah

✅ **Models** - Sudah memiliki `fromJson` dan `toJson`  
✅ **Controllers** - Hanya call repository methods  
✅ **Repositories** - Interface tetap sama  
✅ **UI/Screens** - Tidak terpengaruh sama sekali  
✅ **Routes & DI** - Tetap sama  

### Yang Perlu Dibuat Baru

❌ **SellerFirebaseDataSource** - Implement semua methods dengan Firebase  
❌ **Firebase Security Rules** - Set proper permissions  
❌ **Firebase Indexes** - Untuk complex queries  
❌ **Error Handling** - FirebaseException mapping to ErrorResponse  

---

## Dependencies

Package yang digunakan:

```yaml
dependencies:
  get: ^4.7.3              # State management & navigation
  dartz: ^0.10.1           # Either monad for error handling
  get_it: ^8.0.3           # Dependency injection
  image_picker: ^1.1.2     # Image selection from gallery/camera
```

---

## Testing Checklist

Untuk memastikan fitur berjalan dengan baik:

- [ ] Buka app dan navigate ke Profile
- [ ] Tap "Toko Saya" dan pastikan masuk ke onboarding screen
- [ ] Step 1: Upload KTP, isi form, cek validasi
- [ ] Step 2: Isi data toko, pilih alamat, upload logo
- [ ] Step 3: Tambahkan produk dengan foto
- [ ] Submit dan cek redirect ke dashboard
- [ ] Di dashboard, cek tampilan store stats
- [ ] Tap menu "Pengaturan Pengiriman" 
- [ ] Toggle beberapa shipping services
- [ ] Back ke dashboard dan pastikan data tersimpan
- [ ] Keluar dari seller mode dan cek profile kembali
- [ ] Re-enter "Toko Saya" untuk memastikan langsung ke dashboard

---

## Future Enhancements

Fitur yang bisa ditambahkan di masa depan:

1. **Order Management** - Kelola pesanan masuk dari buyer
2. **Product Management** - CRUD products, bulk operations
3. **Store Analytics** - Grafik penjualan, visitor stats
4. **Chat with Buyers** - In-app messaging
5. **Promotion Tools** - Vouchers, flash sales
6. **Withdrawal System** - Request payout ke rekening
7. **Store Verification Process** - Admin approval flow
8. **Notification System** - Push notif untuk order baru
9. **Multi-image Editor** - Crop, filter untuk product photos
10. **Shipping Label** - Generate label otomatis

---

## Troubleshooting

### Error: "No route defined for /seller/onboarding"
**Solution**: Pastikan `app_routes.dart` sudah di-update dan app di-restart

### Error: "SellerDataSource not registered"
**Solution**: Check `data_source_module.dart` dan pastikan DI modules di-load di main.dart

### Error: "Image picker not working"
**Solution**: 
- Android: Add permission ke `AndroidManifest.xml`
- iOS: Add permission ke `Info.plist`

### Data tidak tersimpan setelah close app
**Expected behavior**: Ini dummy data, disimpan di memory saja. Akan persist setelah integrasi Firebase.

---

## Kontak & Support

Jika ada pertanyaan atau issue, hubungi development team atau buat issue di repository.

**Happy Selling! 🎉**
