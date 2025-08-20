import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class ImageCacheService {
  final Dio dio = Dio();

  Future<String> downloadAndSaveImage(String imageUrl, String fileName) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName';

      final file = File(filePath);
      if (await file.exists()) {
        return filePath;
      }
      final response = await dio.download(imageUrl, filePath);

      return filePath;
    } catch (e) {
      throw Exception('Error downloading image: $e');
    }
  }

  Future<String?> getCachedImagePath(String imageUrl) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = imageUrl.split('/').last;
      final filePath = '${directory.path}/$fileName';

      final file = File(filePath);
      if (await file.exists()) {
        return filePath;
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Error checking cached image: $e');
    }
  }

  Future<void> clearCache() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final dir = Directory(directory.path);
      final files = dir.listSync();

      for (var file in files) {
        if (file is File) {
          await file.delete();
        }
      }
    } catch (e) {
      throw Exception('Error clearing cache: $e');
    }
  }

  Future<String?> downloadAndCacheImage(String imageUrl) async {
    try {
      final fileName = imageUrl.split('/').last;
      final cachedImagePath = await getCachedImagePath(imageUrl);

      if (cachedImagePath != null) {
        return cachedImagePath;
      }

      return await downloadAndSaveImage(imageUrl, fileName);
    } catch (e) {
      throw Exception('Error downloading and caching image: $e');
    }
  }

  Future<String?> getImage(String imageUrl) async {
    try {
      final cachedImagePath = await getCachedImagePath(imageUrl);

      if (cachedImagePath != null) {
        return cachedImagePath;
      }

      return await downloadAndCacheImage(imageUrl);
    } catch (e) {
      throw Exception('Error getting image: $e');
    }
  }
}
