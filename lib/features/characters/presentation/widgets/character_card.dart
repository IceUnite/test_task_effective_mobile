import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rik_and_morty/features/characters/data/models/character_model.dart';

class CharacterCard extends StatefulWidget {
  final CharacterModel character;
  final Function(CharacterModel) onFavoriteToggle;

  const CharacterCard({
    Key? key,
    required this.character,
    required this.onFavoriteToggle,
  }) : super(key: key);

  @override
  State<CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<CharacterCard> {
  bool _animateFavorite = false;

  bool _isLocalPath(String path) {
    return path.startsWith('/') || path.startsWith('file://');
  }

  Widget _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'alive':
        return const Icon(Icons.circle, color: Colors.green, size: 12);
      case 'dead':
        return const Icon(Icons.circle, color: Colors.red, size: 12);
      default:
        return const Icon(Icons.circle, color: Colors.grey, size: 12);
    }
  }

  @override
  Widget build(BuildContext context) {
    final character = widget.character;
    final isLocal = _isLocalPath(character.image);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: isLocal
                  ? Image.file(
                File(character.image),
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              )
                  : Image.network(
                character.image,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    character.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4.0),
                  Row(
                    children: [
                      _statusIcon(character.status),
                      const SizedBox(width: 6.0),
                      Text(character.status, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Text('Species: ${character.species}', style: Theme.of(context).textTheme.bodySmall),
                  Text('Gender: ${character.gender}', style: Theme.of(context).textTheme.bodySmall),
                  Text('Origin: ${character.origin}', style: Theme.of(context).textTheme.bodySmall),
                  Text('Location: ${character.location}', style: Theme.of(context).textTheme.bodySmall),
                  Text('ID: ${character.id}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.grey)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() => _animateFavorite = true);
                widget.onFavoriteToggle(character);
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (mounted) setState(() => _animateFavorite = false);
                });
              },
              child: Icon(
                character.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: character.isFavorite ? Colors.red : Colors.grey,
              )
                  .animate(target: _animateFavorite ? 1 : 0)
                  .scale(duration: 300.ms, begin: const Offset(1, 1), end: const Offset(1.3, 1.3))
                  .then()
                  .scale(duration: 200.ms, begin: const Offset(1.3, 1.3), end: const Offset(1, 1)),
            ),
          ],
        ),
      ),
    );
  }
}