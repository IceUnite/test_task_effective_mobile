import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:rik_and_morty/features/characters/data/models/character_model.dart';
import '../../../core/utils/image_cache_service.dart';

class CharacterRepository {
  final Dio _dio;
  final Box<CharacterModel> _characterBox;

  CharacterRepository(this._dio, this._characterBox);

  Future<List<CharacterModel>> getCharacters({int page = 1}) async {
    try {
      final response = await _dio.get(
        '/character',
        queryParameters: {'page': page},
      );

      if (response.statusCode == 200) {
        final results = response.data['results'] as List;
        List<CharacterModel> characters = results
            .map((json) => CharacterModel.fromJson(json))
            .toList();
        return characters;
      } else {
        throw Exception('Failed to load characters');
      }
    } catch (e) {
      throw Exception('Failed to load characters from the server: $e');
    }
  }

  Future<void> saveCharactersToLocalStorage(List<CharacterModel> characters) async {
    try {
      for (var character in characters) {
        final existing = _characterBox.get(character.id);

        final updatedCharacter = character.copyWith(
          isFavorite: existing?.isFavorite ?? character.isFavorite,
        );

        await _characterBox.put(updatedCharacter.id, updatedCharacter);
      }
    } catch (e) {
      throw Exception('Failed to save characters to local storage: $e');
    }
  }


  Future<List<CharacterModel>> getCharactersFromLocalStorage() async {
    try {
      return _characterBox.values.toList();
    } catch (e) {
      throw Exception('Failed to get characters from local storage: $e');
    }
  }


  Future<List<CharacterModel>> getCharactersWithImagesFromCache(
      List<CharacterModel> characters, ImageCacheService imageCacheService) async {
    for (int i = 0; i < characters.length; i++) {
      final character = characters[i];
      final imagePath = await imageCacheService.getCachedImagePath(character.image);
      if (imagePath != null) {
        characters[i] = character.copyWith(image: imagePath);
      }
    }
    return characters;
  }


  Future<List<CharacterModel>> getCharactersWithImages(
      List<CharacterModel> characters, ImageCacheService imageCacheService) async {
    for (int i = 0; i < characters.length; i++) {
      final imagePath = await imageCacheService.downloadAndCacheImage(characters[i].image);
      characters[i] = characters[i].copyWith(image: imagePath);
    }
    return characters;
  }

  Future<void> saveLastPage(int page) async {
    final box = await Hive.openBox('character_cache');
    await box.put('last_page', page);
  }

  Future<int> getLastSavedPage() async {
    final box = await Hive.openBox('character_cache');
    return box.get('last_page', defaultValue: 1);
  }

}
