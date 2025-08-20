part of 'character_bloc.dart';

abstract class CharacterEvent extends Equatable {
  const CharacterEvent();

  @override
  List<Object?> get props => [];
}

class LoadCharacters extends CharacterEvent {


  const LoadCharacters();


}

class ToggleFavorite extends CharacterEvent {
  final CharacterModel character;

  const ToggleFavorite(this.character);

  @override
  List<Object?> get props => [character];
}

class ClearCharacters extends CharacterEvent {}
