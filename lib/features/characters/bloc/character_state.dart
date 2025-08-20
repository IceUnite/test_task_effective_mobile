// character_state.dart

part of 'character_bloc.dart';

abstract class CharacterState extends Equatable {
  const CharacterState();

  @override
  List<Object> get props => [];
}

class CharacterInitial extends CharacterState {}

class CharacterLoading extends CharacterState {
  final List<CharacterModel> characters;

  const CharacterLoading({this.characters = const []});

  @override
  List<Object> get props => [characters];
}
class CharacterLoaded extends CharacterState {
  final List<CharacterModel> characters;
  final int currentPage;
  final bool hasReachedEnd;
  final bool fromCache;

  const CharacterLoaded({
    required this.characters,
    required this.currentPage,
    required this.hasReachedEnd,
    this.fromCache = false,
  });

  @override
  List<Object> get props => [characters, currentPage, hasReachedEnd, fromCache];
}

class CharacterError extends CharacterState {
  final String message;

  const CharacterError(this.message);

  @override
  List<Object> get props => [message];
}
