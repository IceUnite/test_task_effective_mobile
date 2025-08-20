import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../characters/bloc/character_bloc.dart';
import '../../../characters/presentation/widgets/character_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Избранные персонажи'),
      body: BlocBuilder<CharacterBloc, CharacterState>(
        builder: (context, state) {
          if (state is CharacterLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CharacterLoaded) {
            final favoriteCharacters = state.characters.where((character) => character.isFavorite).toList();

            if (favoriteCharacters.isEmpty) {
              return const Center(child: Text('Нет избранных персонажей.'));
            }

            return ListView.builder(
              itemCount: favoriteCharacters.length,
              itemBuilder: (context, index) {
                final character = favoriteCharacters[index];
                return CharacterCard(
                  character: character,
                  onFavoriteToggle: (character) {
                    // Обработчик для переключения избранного
                    context.read<CharacterBloc>().add(ToggleFavorite(character));
                  },
                );
              },
            );
          } else if (state is CharacterError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
