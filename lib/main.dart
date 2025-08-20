import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:rik_and_morty/core/theme/app_theme_cubit.dart';
import 'package:rik_and_morty/core/theme/app_themes.dart';
import 'package:rik_and_morty/core/bloc/bloc_providers.dart';

// import 'locator.dart';
import 'core/utils/locator.dart';
import 'features/characters/data/models/character_model.dart';
import 'features/navigation/app_router.dart';

void main() async {
  // Инициализация Hive
  await Hive.initFlutter();
  // await Hive.deleteFromDisk();  // Очистка всех данных Hive

  // Регистрируем адаптер для CharacterModel
  Hive.registerAdapter(CharacterModelAdapter());

  // Ожидаем настройки зависимостей
  await setupLocator();

  // Обеспечиваем завершение всех асинхронных операций перед запуском приложения
  WidgetsFlutterBinding.ensureInitialized();

  // Запуск приложения
  runApp(const RickAndMortyApp());
}


class RickAndMortyApp extends StatelessWidget {
  const RickAndMortyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        ...AppBlocProviders.all,
        BlocProvider(create: (_) => AppThemeCubit()),
      ],
      child: BlocBuilder<AppThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: 'Rick and Morty',
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
