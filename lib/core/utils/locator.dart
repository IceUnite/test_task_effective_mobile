import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:rik_and_morty/features/characters/data/character_repository.dart';
import 'package:rik_and_morty/core/utils/image_cache_service.dart';

import '../../features/characters/data/models/character_model.dart';

final locator = GetIt.instance;

Future<void> setupLocator() async {
  final box = await Hive.openBox<CharacterModel>('favoriteCharacters');

  locator.registerLazySingleton<Dio>(() {
    final dio = Dio(BaseOptions(baseUrl: 'https://rickandmortyapi.com/api'));

    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        compact: false,
      ),
    );

    return dio;
  });

  locator.registerLazySingleton<ImageCacheService>(() => ImageCacheService());

  locator.registerLazySingleton<CharacterRepository>(() {
    return CharacterRepository(locator<Dio>(), box,);
  });
}
