import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';

class SupabaseStorageService {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  static const String productImagesBucket = 'book-images';

  Future<Either<ErrorResponse, String>> uploadProductImage(XFile imageFile) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = imageFile.name.split('.').last;
      final fileName = 'book_$timestamp.$extension';
      final filePath = 'books/$fileName';

      final file = File(imageFile.path);
      final bytes = await file.readAsBytes();
      
      print('Uploading ke Supabase: $filePath (${bytes.length} bytes)');

      await _supabase.storage
          .from(productImagesBucket)
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              contentType: 'image/$extension',
              upsert: false, 
            ),
          );

      final publicUrl = _supabase.storage
          .from(productImagesBucket)
          .getPublicUrl(filePath);

      print('Upload berhasil: $publicUrl');
      
      return Right(publicUrl);
    } on StorageException catch (e) {
      print('Supabase Storage Error: ${e.message}');
      
      if (e.statusCode == '404') {
        return Left(ErrorResponse(
          code: 404,
          message: 'Bucket "$productImagesBucket" tidak ditemukan. Buat bucket di Supabase Console.',
        ));
      } else if (e.statusCode == '403' || e.statusCode == '401') {
        return Left(ErrorResponse(
          code: 403,
          message: 'Tidak memiliki izin upload. Periksa Storage Policy di Supabase.',
        ));
      } else if (e.message.toLowerCase().contains('duplicate')) {
        return Left(ErrorResponse(
          code: 409,
          message: 'File dengan nama yang sama sudah ada.',
        ));
      }
      
      return Left(ErrorResponse(
        code: 500,
        message: 'Gagal upload ke Supabase: ${e.message}',
      ));
    } catch (e) {
      print('Upload Error: $e');
      return Left(ErrorResponse(
        code: 500,
        message: 'Kesalahan upload: ${e.toString()}',
      ));
    }
  }

  Future<Either<ErrorResponse, String>> updateProductImage({
    required String oldImageUrl,
    required XFile newImageFile,
  }) async {
    try {
      final uri = Uri.parse(oldImageUrl);
      final pathSegments = uri.pathSegments;
      
      final bucketIndex = pathSegments.indexOf(productImagesBucket);
      if (bucketIndex == -1) {
        return Left(ErrorResponse(
          code: 400,
          message: 'URL tidak valid atau bukan dari bucket book-images',
        ));
      }
      
      final oldFilePath = pathSegments.skip(bucketIndex + 1).join('/');
      
      final file = File(newImageFile.path);
      final bytes = await file.readAsBytes();
      final extension = newImageFile.name.split('.').last;
      
      print('Updating file: $oldFilePath');
      
      await _supabase.storage
          .from(productImagesBucket)
          .uploadBinary(
            oldFilePath,
            bytes,
            fileOptions: FileOptions(
              contentType: 'image/$extension',
              upsert: true,
            ),
          );
      
      final publicUrl = _supabase.storage
          .from(productImagesBucket)
          .getPublicUrl(oldFilePath);
      
      print('Update berhasil: $publicUrl');
      
      return Right(publicUrl);
    } on StorageException catch (e) {
      print('Update Error: ${e.message}');
      
      if (e.statusCode == '404') {
        return Left(ErrorResponse(
          code: 404,
          message: 'File lama tidak ditemukan. Upload file baru saja.',
        ));
      } else if (e.statusCode == '403' || e.statusCode == '401') {
        return Left(ErrorResponse(
          code: 403,
          message: 'Tidak memiliki izin update. Periksa Storage Policy di Supabase.',
        ));
      }
      
      return Left(ErrorResponse(
        code: 500,
        message: 'Gagal update gambar: ${e.message}',
      ));
    } catch (e) {
      print('Update Error: $e');
      return Left(ErrorResponse(
        code: 500,
        message: 'Kesalahan update gambar: ${e.toString()}',
      ));
    }
  }

  Future<Either<ErrorResponse, bool>> deleteProductImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      
      final bucketIndex = pathSegments.indexOf(productImagesBucket);
      if (bucketIndex == -1) {
        return Left(ErrorResponse(
          code: 400,
          message: 'URL tidak valid atau bukan dari bucket book-images',
        ));
      }
      
      final filePath = pathSegments.skip(bucketIndex + 1).join('/');
      
      print('🗑️ Menghapus file: $filePath');
      
      await _supabase.storage
          .from(productImagesBucket)
          .remove([filePath]);
      
      print('File berhasil dihapus');
      return const Right(true);
    } on StorageException catch (e) {
      print('Delete Error: ${e.message}');
      return Left(ErrorResponse(
        code: 500,
        message: 'Gagal hapus gambar: ${e.message}',
      ));
    } catch (e) {
      print('Delete Error: $e');
      return Left(ErrorResponse(
        code: 500,
        message: 'Kesalahan hapus gambar: ${e.toString()}',
      ));
    }
  }
}
