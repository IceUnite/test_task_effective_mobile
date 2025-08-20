import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rik_and_morty/features/characters/data/character_repository.dart';
import 'package:rik_and_morty/features/characters/data/models/character_model.dart';
import '../../../core/utils/image_cache_service.dart';

part 'character_event.dart';
part 'character_state.dart';

class CharacterBloc extends Bloc<CharacterEvent, CharacterState> {
  final CharacterRepository characterRepository;
  final ImageCacheService imageCacheService;
  bool isFetching = false;

  CharacterBloc(this.characterRepository, this.imageCacheService) : super(CharacterInitial()) {
    on<ClearCharacters>((event, emit) {
      emit(CharacterInitial());
    });

    on<LoadCharacters>((event, emit) async {
      if (isFetching) return;
      isFetching = true;

      try {
        final currentState = state;
        int lastSavedPage = await characterRepository.getLastSavedPage();
        int nextPage = lastSavedPage;
        List<CharacterModel> allCharacters = [];

        if (currentState is! CharacterLoaded) {
          emit(CharacterLoading());
          debugPrint('State: CharacterLoading');

          List<CharacterModel> cachedCharacters = await characterRepository.getCharactersFromLocalStorage();
          cachedCharacters = await characterRepository.getCharactersWithImagesFromCache(cachedCharacters, imageCacheService);

          if (cachedCharacters.isNotEmpty) {
            emit(CharacterLoaded(
              characters: cachedCharacters,
              currentPage: lastSavedPage,
              hasReachedEnd: false,
              fromCache: true,
            ));
            debugPrint('State: CharacterLoaded from CACHE');
            isFetching = false;
            return;
          }
        }

        if (currentState is CharacterLoaded) {
          if (currentState.hasReachedEnd && !currentState.fromCache) {
            isFetching = false;
            return;
          }

          nextPage = currentState.currentPage + 1;
          allCharacters = List.from(currentState.characters);
        }
        final hasInternet = await _isConnectedToInternet();
        if (!hasInternet) {
          emit(CharacterError('Нет интернета и больше нет данных.'));
          debugPrint('State: CharacterError (no internet)');
          isFetching = false;
          return;
        }

        final result = await characterRepository.getCharacters(page: nextPage);
        if (result == null || result.isEmpty) {
          emit(CharacterLoaded(
            characters: allCharacters,
            currentPage: nextPage,
            hasReachedEnd: true,
            fromCache: false,
          ));
          debugPrint('State: CharacterLoaded (empty result from API)');
          isFetching = false;
          return;
        }

        List<CharacterModel> newCharacters = await characterRepository.getCharactersWithImages(result, imageCacheService);

        final existingIds = allCharacters.map((c) => c.id).toSet();
        final uniqueCharacters = newCharacters.where((c) => !existingIds.contains(c.id)).toList();

        allCharacters.addAll(uniqueCharacters);
        await characterRepository.saveCharactersToLocalStorage(allCharacters);
        await characterRepository.saveLastPage(nextPage);

        emit(CharacterLoaded(
          characters: allCharacters,
          currentPage: nextPage,
          hasReachedEnd: result.isEmpty,
          fromCache: false,
        ));

        debugPrint('State: CharacterLoaded from NETWORK, page $nextPage');
      } catch (e) {
        emit(CharacterError('Ошибка загрузки: ${e.toString()}'));
        debugPrint('State: CharacterError (${e.toString()})');
      } finally {
        isFetching = false;
      }
    });







    on<ToggleFavorite>((event, emit) async {
      final currentState = state;

      if (currentState is CharacterLoaded) {
        final updatedCharacter = event.character.copyWith(
          isFavorite: !event.character.isFavorite,
        );

        final updatedCharacters = List<CharacterModel>.from(currentState.characters);
        final index = updatedCharacters.indexWhere((character) => character.id == updatedCharacter.id);

        if (index != -1) {
          updatedCharacters[index] = updatedCharacter;
        }

        await characterRepository.saveCharactersToLocalStorage(updatedCharacters);

        emit(CharacterLoaded(
          characters: updatedCharacters,
          currentPage: currentState.currentPage,
          hasReachedEnd: currentState.hasReachedEnd,
        ));
      }
    });
    }


    Future<bool> _isConnectedToInternet() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (_) {
      return false;
    }
  }
}
