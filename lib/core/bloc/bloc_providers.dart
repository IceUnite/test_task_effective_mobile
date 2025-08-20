import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/single_child_widget.dart';
import 'package:rik_and_morty/features/characters/data/character_repository.dart';
import 'package:rik_and_morty/core/utils/image_cache_service.dart';

import '../../features/characters/bloc/character_bloc.dart';
import '../utils/locator.dart';

class AppBlocProviders {
  static List<SingleChildWidget> all = [
    BlocProvider<CharacterBloc>(
      create: (context) => CharacterBloc(
        locator<CharacterRepository>(),
        locator<ImageCacheService>(),
      ),
    ),
  ];
}
